# Skyrim Pacifist: feasibility and implementation plan

## The maintainer's two goals

Stated by the maintainer on 2026-12-29. Later design choices follow these;
the first comes before the second.

1. **Keep a chosen category of the journal's statistics at 0.** The player
   picks the category, such as kills or crime. The oath gives it a story and
   the boon rewards it. What the journal shows matters more than the spirit
   of the oath.
2. **Still be able to empty the quest log while playing this way.** Some
   quests are forced on the player, the three main stories (Skyrim,
   Dawnguard and Dragonborn) above all. The mod must offer a way to finish
   them that keeps the first goal.

The oaths themselves, and everything decided about them, are in
[OATHS.md](OATHS.md). Roadmap set by the maintainer on 2026-12-29: the
new-game check (done), the life oath's boon (mercy, done), the crime oath
(built 2026-12-30, untested), then more oaths from the character log. The
Harkon and Miraak checks come later.

## Goal of v1

> Written before Oathkeeper's Mercy. "Lowering the tracked counters" below
> now has one exception, decision P13 in [PROTECTED.md](PROTECTED.md): the
> mod may take back what its own script kill just added.

Allow a player to finish Skyrim's main quest without the game recording a kill
against them, without exploits, console commands, or lowering the tracked
counters. The Dragonborn can still help through movement, healing, crowd
control, and quest-required shouts. In v1, another actor can still defeat a foe
if Skyrim does not credit the kill to the player. The mod adds **Pacifist Mode** and a main-quest compatibility patch,
not new content.

The maintainer has already verified the vanilla main-quest route before
Alduin without a credited kill, and reports that other pacifist players have
also done it. Use that as the baseline for untouched quests. It does not
establish that the mod works; the first release verifies changed behavior
and the Alduin finish rather than requiring a replay of unmodified quests.

## v1 targets

PC Skyrim Special Edition with the Anniversary Edition content installed is
our development and reference test setup. **Xbox is also a v1 release target**,
so build the core against vanilla Papyrus from the start. Record the actual PC
runtime, storefront, Creation Kit version, and Xbox model/game version at test
time. Don't make paid Anniversary Creations required masters unless a feature
explicitly needs one; test that the Anniversary loadout works. PlayStation is
not a v1 commitment.

## What's feasible

| Question | Finding |
| --- | --- |
| Can we remove Protected without removing Essential? | Yes, for actor bases. Vanilla Papyrus has `ActorBase.SetProtected(false)`; a plugin can also clear the base flag. An active quest alias can override the base flag. A scripted immunity can be independent of both. |
| Can we react to tracked stats as events? | Only some. Skyrim SE's vanilla `RegisterForTrackedStatsEvent()` takes no arguments. Its `OnTrackedStatsEvent(name, value)` covers counters such as locks picked, pockets picked, some crafting, and hold bounties. The documented list does not include the main kill counters. |
| Can we fail on a recorded kill anyway? | Yes, by reading `Game.QueryStat` and detecting an increase. Vanilla Papyrus polling is near-immediate in normal play, not synchronous or guaranteed within a fixed interval. Verify latency on the target runtime before calling it instant. |
| Can the heroes finish Alduin without a player kill? | Yes in the [disposable PC comparison](FIRST-PC-SESSION.md#pc-gameplay-results-2026-12-17). With Protected off in `MQ305` stage 120, the heroes finished him and the player returned to Skyrim with all six counters unchanged. This is feasibility evidence, not clean-run or Xbox validation. |

References: Skyrim SE script declarations and Creation Kit notes for
[SetProtected](https://papyrus.bellcube.dev/skyrimse/script/actorbase/function/setprotected/),
[RegisterForTrackedStatsEvent](https://papyrus.bellcube.dev/skyrimse/script/form/function/registerfortrackedstatsevent/),
[OnTrackedStatsEvent](https://papyrus.bellcube.dev/skyrimse/script/form/event/ontrackedstatsevent/),
and [QueryStat](https://papyrus.bellcube.dev/skyrimse/script/game/function/querystat/).
Compile against the game's vanilla script sources, not a Starfield API or an
SKSE-extended source folder.

## v1: Pacifist Mode rules

> **Changed again on 2026-12-29.** A zero record is required after all, and
> breaking an oath means death: see [OATHS.md](OATHS.md). The note below and the
> bullets under it are kept as history.
>
> **Superseded in part (2026-12-26, maintainer's decision).** The
> controller is an oath, not a zero-kill-only mode with a permanent Failed
> state. It can be sworn on any save, with or without earlier kills, and
> forsaken and sworn again. A recorded kill does not fail the run: the
> player chooses between death and forsaking the oath. States are
> Inactive, Active and Judged. Where the bullets below say otherwise
> (mandatory zero baseline, Failed, "the run ends"), do not implement
> them; [CONTROLLER.md](CONTROLLER.md) is current. The script still
> records whether an oath began at zero kills.

- Ship an ESP and original Papyrus scripts, starting on PC Skyrim Special Edition.
  Record the exact game runtime, official masters and load order used for testing.
  No SKSE, SkyUI/MCM, or native DLLs in the core. Use vanilla in-game settings
  and messages so the same challenge rules work on Xbox.
- Keep one save-local run state: Inactive, Active, or Failed. For the
  zero-kill campaign, require a clean starting save with zero monitored kill
  counts. Persist the baseline and enabled rules; never rebaseline on load
  or let an active run silently reset when settings change.
- Use `Game.QueryStat` for People, Animals, Creatures, Undead, Daedra and
  Automatons Killed. Verify which counter(s) dragons and quest bosses
  actually increment; deliberately test overlapping counters such as Bunnies
  Slaughtered and Murders without failing twice. Dragon Souls Collected is
  not a reliable proxy for a credited kill.
- A start-enabled controller quest and player alias can initialize the rules
  and reconcile on [OnPlayerLoadGame](https://papyrus.bellcube.dev/skyrimse/script/actor/event/onplayerloadgame/).
  Use one
  [single-update loop](https://papyrus.bellcube.dev/skyrimse/script/form/function/registerforsingleupdate/)
  while active (start with 0.5–1 second and measure). Registered events request
  an early check for supported counters. Reconcile before declaring victory,
  and check for delayed counter updates in the finale. Test activation on
  both a fresh game and a supported existing save; first-load alias delivery
  is not guaranteed.
- On the first confirmed prohibited increase, latch Failed before showing UI,
  stop monitoring, and show the offending rule and counter. The run ends and
  the player can load an earlier save or start over from Skyrim's normal
  menus. Don't delete or overwrite saves, force-quit, or change a stat.
  Failed saves should still read Failed on reload. This is enforceable in
  normal play, not an anti-cheat system.
- Use attribution as the game reports it. Test player, hired follower,
  summon, temporary quest ally, trap and scripted defeats separately.
  A follower kill fails if it increases a monitored player counter; don't
  assume all follower kills count, or exempt a follower when they do count.

### Optional challenges, off by default

- **Crime:** Track confirmed offense counters such as Assaults, Murders,
  Items Stolen, Items Pickpocketed, Horses Stolen and Trespasses. Use positive
  bounty changes as an extra signal, not as the sole definition of crime.
  Verify witnessed vs. unwitnessed cases, as well as bounty payment, arrest
  and scripted/quest-driven bounties. A crime Skyrim does not record is out
  of scope. (Overruled 2026-12-29: Locks Picked breaks the crime oath; the
  Tower Stone is the way through locks.) Allow lockpicking by default: Locks Picked counts lawful picks
  too. A strict no-lockpicking rule may watch that counter; allowing lockpicking
  does not exempt independent trespass, theft, or bounty changes.
- **Weapons:** Separate attacks from equipping, and decide whether unarmed
  attacks, utility shouts, or defensive actions qualify. Favorite Weapon is
  not a swing counter. True no-use enforcement needs a separate tested input
  or actor-action signal; an
  [SKSE actor-action hook](https://papyrus.bellcube.dev/skyrimse/script/form/function/registerforactoraction/)
  is PC-only and out of scope for the shared v1 build. Defer a rule that needs
  it rather than ship unequal behavior. Don't describe partial detection as
  full coverage.
- **Crafting and foraging:** Some crafting counters emit events; read counters
  like Ingredients Harvested or Potions Mixed when they don't. Test exact
  coverage on the supported build. A restriction that blocks a required
  quest action is a distinct challenge, not part of the full-campaign promise.

## v1: make the main quest completable

1. Inventory the main-quest blockers in the Creation Kit or
   [xEdit](https://tes5edit.github.io/docs/). For each, record the actor base
   and encounter reference, every active relevant quest alias, and any
   scripts or conditions that prevent defeat or gate progression.
2. Start with narrow record overrides for confirmed blockers: clear
   **Protected** where it takes effect, preserve **Essential** on the base and
   aliases, and preserve unrelated invulnerability. Check reuse of the actor
   base and load-order conflicts. A runtime call is useful for a controlled
   spike, but isn't per-reference and doesn't beat an alias override. Don't
   ship a blanket clear of every Protected NPC: it can let enemies kill quest
   actors before their scenes and objectives run. Broader normalization can
   be a later opt-in only after compatibility testing.
3. Prioritize **Dragonslayer (`MQ305`)**. Inspect both Sovngarde (`MQ304`) and
   Dragonslayer for the earliest affected alias fill or setup fragment. Start
   each trial from a copy of the same save made **before the earliest affected
   quest or encounter initializes**, or from a fresh game if needed. Use the
   same runtime and load order except for the protection-only patch. Log quest
   stages, loaded actor references, filled aliases and effective protection
   in both variants. Use a late pre-fight save for quick iteration only,
   not to rule out a record or alias change.
   - **Vanilla, heroes only:** Check whether Gormlaith, Hakon or Felldir can
     finish the encounter without the player delivering the final blow.
   - **Vanilla, player finisher:** In a separate trial, finish Alduin as the
     player. This tests attribution even if the heroes stall in vanilla.
   - **Protection-only patch, heroes only:** Check who lands the finishing
     blow and whether the existing finale runs through the return to Skyrim.
   - Use a report-only monitor for these trials so the failure UI cannot
     interrupt measurement. Compare the in-game General Stats with logged
     `Game.QueryStat` values at baseline, after defeat, and after returning
     to Skyrim. If the player finish also shows zero, reconcile whether
     that's actual behavior on the target build or a monitoring gap before
     drawing conclusions. Independently confirm the monitor with an ordinary
     kill known to be credited to the player on a disposable save.
   - Before changing scripts, inspect the encounter's actor flags, aliases,
     source scripts and stage fragments for a player-only damage gate,
     defeat transition or forced kill credit. A walkthrough is not proof of
     what enforces the gate.
4. If changing protection alone fails, patch the smallest encounter-specific
   condition so an eligible hero can trigger the existing finale. Preserve
   the mist and Dragonrend mechanics, scripted death sequence, objective
   completion, Tsun's dialogue and return to Skyrim. No forced quest-stage
   skip, hidden player-attributed kill, or decrement of the game's stats.
   If the normal sequence can't be preserved with zero credited kills,
   report the blocker before claiming full support.
5. Prefer an Alduin-only encounter patch if it works. Review the changed
   records for effects on earlier quests. Spot-check each earlier quest or
   shared record that is affected, with Pacifist Mode on and off where
   relevant. Unmodified quests do not need another end-to-end playthrough.
   Don't promise optional faction quests, DLC, or modded questlines in v1.

## Proposed PRs and release gates

1. **Feasibility spike:** On Windows, compile vanilla scripts; log tracked
   events and queried deltas during representative kills, crimes and
   crafting. Run the three Alduin trials above from a shared baseline that
   predates encounter setup. Record exact source/record names, quest outcomes,
   General Stats, and the corresponding logged counters.
2. **Pacifist Mode controller:** Implement baseline, latch, reload handling and
   core failure UI. Add optional crime and stat rules only where verified.
   Test positive and negative attribution, duplicate event/poll delivery,
   unrelated stat changes, existing saves, and loading before/after failure.
   Status (2026-12-27): the core controller is built as the oath described
   in the note under "v1: Pacifist Mode rules". Its
   [sources and setup](CONTROLLER.md) were compiled on PC, the plugin is
   committed as `Data/PacifistMode.esp`, and the core cases of the
   [test checklist](CONTROLLER-TEST.md) passed on PC. Do not repeat those;
   the checklist lists what passed, on which source revision, and what is
   still unverified. Later review changes to the judgement and scheduling
   logic compiled at `ffc807c` and the maintainer reported them working,
   without itemising the checks; the individual tests have not been
   recorded as passed on that build. Sections H, J and K, parts of I, and
   Xbox remain unverified. Optional crime and stat rules are not
   started.
   > **Direction changed (2026-12-27, maintainer's decision).** Item 3
   > below is replaced by one general rule: while the oath holds,
   > Protected is removed from enemies, built into the existing plugin.
   > No quest-by-quest patches. See [PROTECTED.md](PROTECTED.md).

3. **Main-quest compatibility:** Keep changes in reviewable, quest-specific
   commits. Test ordinary, protected and essential actors, protected aliases,
   and non-pacifist progression with Pacifist Mode off. Test the supported
   load order and document conflicts rather than silently overwriting them.
4. **Release:** Validate the tracker, a zero-kill Dragonslayer finish from
   a suitable pre-setup baseline, and any earlier behavior the patch changes.
   Confirm the finale and return to Skyrim without a Health boost or skipped
   setup, on PC and Xbox. Distinguish the known vanilla route from what was
   tested with the mod enabled. An end-to-end mod-enabled playthrough is
   optional additional evidence, not a first-release gate. Follow the
   [walkthrough and validation checklist](FIRST-PC-SESSION.md#6-what-counts-as-a-pass).
   Document rules, unsupported cases, installation and safe rollback to a
   pre-mod save. Build and package the Xbox plugin and compiled Papyrus scripts
   with the PC [Creation Kit](https://store.steampowered.com/app/1946180/), then
   use [Bethesda Creations](https://creations.bethesda.net/skyrim) for Xbox
   distribution. Verify the available test visibility at upload time; if using
   a public work-in-progress listing, get maintainer approval before publishing.
   On the actual Xbox, verify installation, activation, kill failure and reload,
   the optional crime toggle, and Dragonslayer through the return to Skyrim.
   On PC, Nexus Mods is an optional second distribution channel. PC progress can
   be released ahead of Xbox, but don't call v1 complete until Xbox passes.

## Undecided: a blessing for oath holders

> **Settled 2026-12-29** for the life oath: its boon is Oathkeeper's Mercy, with
> no tiers. Faster skill growth stays an idea only.

An idea to settle later, not part of the controller PR. Nothing is built.

- While the oath holds, the mod could grant a power, ability or item. A
  pure oath (zero kills on record when sworn) gets it at full strength. An
  oath sworn with kills gets less: half, or a step down by kill count.
- **Open: what the blessing does.** Candidates that support pacifist play:
  a calming power, damage resistance, faster movement or sneaking, better
  prices or persuasion. A passive effect is easier to tier than a usable
  power.
- Likely shape: a few fixed tiers as separate records, with the script
  granting the one that matches. Vanilla Papyrus cannot easily rescale a
  spell at run time, and tiers behave the same on PC and Xbox.
- Grant on swearing; remove on forsaking or judgement. The tier is fixed
  at swearing, because kills cannot rise while the oath holds.
- The controller already keeps what this needs: `GetKillsAtOath()` and
  `IsZeroKillRun()`. No history of past oaths is required, since the
  game's counters never decrease.
- Check that the blessing cannot itself cause a credited kill, and decide
  whether it should count against a "no outside help" reading of the
  zero-kill campaign.

## Undecided: more oaths, each with its own blessing

> **Mostly settled 2026-12-29**, see [OATHS.md](OATHS.md): oaths are independent
> (O2), breaking any of them means death (O3), and each has its own power (O5).
> The crime oath's boon is taking back trespass and false accusation, not gold.
> O1 has candidates there. O4 stays open for later oaths.

The maintainer's idea (2026-12-27), recorded to settle later. Nothing is
built and nothing here is agreed beyond the idea itself. It is not
permission to implement.

- The mod could offer several oaths, not only the Oath to Take No Life.
  The maintainer's example: an **oath to commit no crime**. Each oath
  would grant its own abilities later.
- This would turn the "Optional challenges, off by default" above (crime,
  weapons, crafting) from settings into oaths of their own, sworn and
  forsaken like the first, and it gives the blessing idea above one
  blessing per oath.
- A crime oath could use the same method as the kill oath: read counters
  with `Game.QueryStat` and compare against the values at swearing. The
  crime bullet above lists the candidate counters and what must be
  verified first (witnessed and unwitnessed crimes, bounty payment,
  quest-driven bounties). None of that has been tested.

The maintainer's further ideas (2026-12-28), recorded, not agreed, not
built:

- Build the **oath to commit no crime** into Pacifist Mode alongside the
  life oath.
- **Boons while an oath holds.** For the life oath: faster skill
  improvement for all skills, around 20%, stacking with the standing
  stones' bonuses. For the crime oath: more gold found, like the
  Imperial's innate luck.
- Feasibility as far as known, none of it tested: a boon can be a hidden
  ability the mod adds while the oath holds and removes otherwise. The
  game already has a skill-gain bonus of this kind (the standing stones,
  Well Rested) and a gold bonus (Imperial Luck); whether they stack as
  wanted needs measuring. The crime oath's detection is as described
  above.
- These touch O2 to O5 below and the blessing section above (which
  proposed tiers by kill count; the new idea is a flat boon).

Open questions for the maintainer:

- [ ] **O1.** Which oaths, beyond no kills and no crime?
- [x] **O2.** Are oaths independent (hold any combination, break one and
  keep the others), or tiers of one vow?
- [x] **O3.** What happens when a different oath is broken: the same
  choice between death and forsaking, or something milder for a lesser
  oath?
- [ ] **O4.** What each oath's blessing is, and whether holding several
  oaths gives more than the sum.
- [x] **O5.** One power with a menu of oaths, or one power per oath?

Notes for whoever designs it:

- The controller currently holds one state and one baseline. Several
  oaths need that per oath; the single polling loop can stay.
- The rule that nothing the mod does may leave a kill counter raised (see
  [PROTECTED.md](PROTECTED.md)) would have an equivalent for each oath:
  the mod must never cause what the oath forbids.
- Order of work is not decided. The Protected-enemies milestone is
  currently next.

## v2: expand the play style

After v1 proves the route, consider nonlethal weapons and skills (restraint,
disarm, stagger, distraction or surrender), plus items and quest alternatives
that reward pacifist choices. For v1, prefer the smallest changes that make
existing quests work and let Skyrim's own counters judge the run.
