# Pacifist Mode controller

> **Superseded (2026-12-30).** [OATHS.md](OATHS.md) describes how the oaths
> work now. This is the record of the life oath's first version. No longer
> true: swearing with kills on record, the choice between death and forsaking,
> waiting to ask again, counters in the boxes, and the record tables and
> Creation Kit steps below.
>
> This page and [MERCY.md](MERCY.md) keep the names of their time. Renamed since:
>
> | Here | Now |
> | --- | --- |
> | `PacifistModeControllerScript` | `PacifistModeLifeOathScript` |
> | `PacifistModeQuest` | `PacifistModeLifeQuest` |
> | `PacifistModePower` | `PacifistModeLifePower` |
> | `PacifistModeMenuEffect` | `PacifistModeLifeEffect` |
> | `PacifistModeMenuInactiveMsg` | `PacifistModeLifeSwearMsg` |
> | `PacifistModeMenuActiveMsg` | `PacifistModeLifeHoldsMsg` |

This is milestone 2 of the [plan](PLAN.md): the vanilla Papyrus controller
that tracks the six kill counters and keeps the run state. It does not
include the optional crime and weapon rules. The controller has since
gained a power for enemies the game protects, with one more script and
four more records: see [MERCY.md](MERCY.md) for its setup and tests.

## Status

| Item | State |
| --- | --- |
| Papyrus sources in [`papyrus/`](../papyrus) | **Compiled without errors or changes** in the Special Edition Creation Kit on 2026-12-26. |
| `PacifistMode.esp` | Built on the maintainer's PC from the steps below and committed as [`Data/PacifistMode.esp`](../Data/PacifistMode.esp). It is the tested build with the current wording. Masters: `Skyrim.esm`, `Update.esm`. |
| Compiled scripts (`.pex`) | **Not in the repository**, by choice. They are build outputs: compile the three sources as in section 3. The compiler also stamps each `.pex` with the builder's Windows user and computer name, so decide whether to blank those before publishing a release package, which must include the `.pex` files. |
| Runtime behavior on PC | **Core behavior tested and passing** on game version 1.7.104.0.8; some edge cases not yet run. See [results so far](CONTROLLER-TEST.md#results-so-far-2026-12-26). |
| Xbox | **Not built, not tested.** The scripts use only vanilla calls, so nothing in them is known to be PC-only. That is a design claim, not a test result. |

### What needs the PC

- Compiling the three scripts.
- Creating the plugin and its records (sections 2–7 below).
- Every item in the test checklist.

Everything else (sources, these instructions, the checklist) can be reviewed
and changed from a phone.

## How it behaves

In the game the mod appears as the **Oath to Take No Life**. Fighting is
allowed; taking a life is not. While the oath holds, a kill that Skyrim
records as the player's is judged: the player must accept death or forsake
the oath.

- **Counters:** People, Animals, Creatures, Undead, Daedra and Automatons
  Killed, read with `Game.QueryStat`. The script changes one only to take
  back the count its own mercy kill just added ([MERCY.md](MERCY.md)).
- **State:** One value stored in the quest script, so it is saved in each
  save: Inactive (no oath), Active (oath holds) or Judged (a kill was
  recorded and the choice below has not led to a death or to forsaking). A
  save always loads with the state it was written with.
- **Menu:** The player gets a lesser power, **Oath to Take No Life**, with a
  one-line description in the Magic menu. It shows the
  state and offers the choice that fits it: swear, or keep or forsake.
- **Swearing:** Allowed on any character, with or without earlier kills. The
  counters at that moment are stored as the baseline and are never replaced
  until the oath is sworn again. The confirmation makes the difference
  plain: with no kills on record it speaks of clean hands and a pure oath;
  otherwise of blood on your hands, with the number of kills. The script
  keeps that number (`GetKillsAtOath()`, and `IsZeroKillRun()` for zero),
  so a later milestone can scale a reward by it or tell a zero-kill
  campaign from an oath taken mid-game. Nothing else about past oaths is
  tracked; the game's own counters already carry every earlier kill.
- **Forsaking:** The power drops an Active oath back to Inactive. The
  counters are checked once more first, so a kill made under the oath is
  still judged. After forsaking, kills are not judged. Swearing again starts
  from the counters as they are then, so it is no longer a zero-kill run.
- **Monitoring:** One `RegisterForSingleUpdate` loop on the quest, running
  only while the oath holds, or while an accepted judgement waits for the
  player to become killable. The default interval is 1 second
  (`PollInterval`). One function, `Reschedule()`, is the only place that
  registers: it unregisters first, then registers again only if the state
  needs the loop.
- **Judgement:** On the first counter above its baseline, the script sets
  Judged and stores the counters before showing anything. Later polls and
  kills do nothing more. A first box names the oath and what was slain, for
  example: *"You swore the Oath to Take No Life, and you have slain a
  person. The Divines have judged you an oathbreaker."* The kind comes from
  which counter rose (person, animal, creature, undead, daedra, Dwarven
  automaton), with a number if more than one.
- **The choice:** A second box offers **Accept the Divines' judgement** or
  **Forsake the oath**.
  - Accepting kills the player. Skyrim then reloads the latest save by
    itself, as after any death. If that save has the oath intact, play
    continues from there. The mod does not choose, write or delete a save.
  - Forsaking ends the oath. The player lives, the state is Inactive, and
    kills are no longer judged. The oath can be sworn again, from the
    counters as they are then.
- **If the player cannot die yet:** After accepting, the script reads four
  flags: the player reference being Essential or a ghost, and the player's
  actor base being Essential or Invulnerable. If any is set, no kill is
  attempted. A box says the Divines cannot claim the player now, and the
  loop watches the flags. When they are clear it **asks the choice again**;
  it does not kill by itself. The power also asks again at any time.
- **One kill attempt per answer:** An Accept answer approves exactly one
  `Kill()` call, made at once. The approval is checked together with the
  state immediately before the call and is used up by it. It is cleared
  first thing on every load. Nothing the controller stores in a save makes
  the controller issue a kill;
  a saved "waiting" flag can only cause the question to be asked again.
  No timing is used to guess whether a load happened.
- **Known limit, not solvable with vanilla calls:** Protection that those
  four flags do not show (god mode, a deferred-kill state in a scripted
  scene) cannot be detected. If the player accepts during it, `Kill()` is
  called once. The engine may then deliver that death later, when the
  scene ends its deferred-kill state, **even if the player has forsaken the
  oath in the meantime**. The script cannot query or cancel this. If the
  player is still alive two seconds after accepting, a box says so in those
  terms. This case has not been tested in a scripted scene.
- **No death without an answer in this session:** Loading a save in the
  Judged state asks the choice again, whatever was answered before the save
  was made. A kill recorded just before a save was written is judged on
  load in the same way. So the controller itself never issues a kill from
  a loaded save without a new answer, and a death-and-reload loop caused by
  the controller's own polling has a way out: choose to forsake. This does
  not cover a death the engine already holds in a deferred-kill state from
  an earlier Accept (see "Known limit" above).
- **Quest log:** `PacifistModeQuest` has no name, stages, objectives or log
  entries, so it should not appear in the journal.
- **Never:** change a stat, delete or write a save, or force-quit.

Status and judgement texts are built in the script and shown with
`Debug.MessageBox`, which is what lets them name the
kind of kill without one Message record per kind. Only the three menus
with buttons are Message records. If the debug boxes turn out not to
display on Xbox, they will need to become Message records.

Not in this milestone: a victory check, tracked-stat events, crime or weapon
rules, and the `MQ305` change. **Protected status is not touched here**;
that belongs to the Alduin compatibility milestone.

This differs from the original plan in ways the maintainer asked for
during review: the oath may be sworn with kills already on record, and a
recorded kill leads to a choice between death and forsaking the oath
instead of a permanent Failed state.

Detection is by polling, so it is not instant. Measure the delay in the
checklist before describing it.

## Review changes (2026-12-27)

Made in response to review on the pull request, after the tests recorded
in the checklist. Compiled on the maintainer's PC at `ffc807c` the same
day, without source changes. The maintainer reported that it worked and
"functions better now", after being asked to repeat kill-and-accept,
kill-and-forsake and the `setessential` sequence; which of those were run
was not itemised. They change what was tested earlier under "cannot die
yet" and "pending death":

- An accepted judgement that cannot be carried out is no longer retried
  every second. The choice is asked again when the flags clear. The
  maintainer's earlier wish was "keep checking, then kill once possible";
  this is "keep checking, then ask once possible", so that no stored
  answer can kill. **Decided:** the maintainer accepted this change on
  2026-12-27 after trying it.
- The real-time gap check and the stored "death chosen" value are removed.
- `Actor.IsEssential()` and `Actor.IsGhost()` are read in addition to the
  two actor-base flags.
- All scheduling goes through `Reschedule()`.
- Saves made with earlier builds carry two variables the script no longer
  has; the game drops them on load. Use fresh disposable saves, or expect a
  save made while a death was pending to simply ask again.

## Open decisions and next steps

- [x] **D1. Accept the deferred-kill limit?** A `Kill()` accepted during
  protection the script cannot read may land later even after forsaking
  (see "Known limit" above). **Decided 2026-12-27: accepted** by the
  maintainer for this milestone, as documented. The reviewer recommends
  running checklist J1 and J2 before a public release. This is not
  evidence that scripted scenes are safe; they are untested.
- [x] **D2. Copy the agent-city master files into this repository?**
  **Decided 2026-12-27: yes**, as a separate pull request (#6).
- Remaining tests: see "Unverified" in the
  [checklist](CONTROLLER-TEST.md#unverified).
- Later milestones, not started: the Alduin `MQ305` patch, the blessing
  idea in the [plan](PLAN.md), optional crime and weapon rules, Xbox
  packaging (which must decide whether to blank the `.pex` name stamps).

## Text pass (2026-12-27)

Decided by the maintainer after the first PC tests and applied to the
sources and to the setup steps below. Recompiled and applied to the local
plugin the same day; the maintainer checked the power's name and
description in the Magic menu and the boxes for swearing and a kill, and
reported the wording correct. The earlier test results were obtained with
the previous wording; the logic did not change apart from the judgement
box no longer receiving counters.

- In-game name: **Oath to Take No Life**, replacing "Pacifist Mode" on the
  power and "oath of peace" in every text. The oath forbids credited kills,
  not weapons or fighting, and the name now says so. The plugin, quest and
  record IDs keep `PacifistMode`.
- **The Divines** replace "the gods" everywhere.
- The judgement choice box no longer lists counters. It nearly always
  showed a single 1, and the box before it names the kill in words.
- Scripted boxes no longer start with a title line; the Message-record
  boxes never showed one, and the text names the oath.
- The power has a description in the Magic menu.

## Creation Kit setup

Names matter: the scripts refer to the property names below exactly.

### 1. Before you start

1. Quit Skyrim. Record the game version and Creation Kit version.
2. If the Alduin experiment's loose `Data/Scripts/QF_MQ305_00046EF2.pex` or
   its ESP is still installed, move it out of `Data` first, as described in
   [the session notes](FIRST-PC-SESSION.md#pc-gameplay-results-2026-12-17).
   The controller tests should run on the vanilla encounter scripts.
3. Copy the three `.psc` files from `papyrus/` into the Creation Kit's script
   source folder. On Special Edition this is normally
   `Data\Source\Scripts`. If your probe script from the first session lives
   in `Data\Scripts\Source` instead, use that folder. The vanilla sources
   (`Game.psc`, `Quest.psc` and so on) must be in the same folder; they were
   needed for the probe, so they should already be there.

### 2. Start the plugin

1. Open the Creation Kit. **File → Data**. Check **Skyrim.esm** and
   **Update.esm**. Do not set an active file. Click **OK** and wait.
2. **File → Save**. Name it `PacifistMode.esp`. Save again after each
   section below.

### 3. Compile the scripts

1. **Gameplay → Papyrus Script Manager**.
2. Filter for `PacifistMode`. Compile in this order (right-click →
   **Compile**): `PacifistModeControllerScript`, then
   `PacifistModePlayerAliasScript`, then `PacifistModeMenuEffectScript`.
   The second and third depend on the first.
3. Each should report success and produce a `.pex` in `Data\Scripts`. If any
   fails, stop and copy the full error text into the PR.

### 4. Messages

Object Window → **Miscellaneous → Message** → right-click → **New**, three
times. Check **Message Box** on all three, set the title to
`Oath to Take No Life` (the game does not display it),
and leave **Owner Quest** empty. `%.0f` is typed literally; the script fills
each one with a counter, in the order shown. **The button order matters.**

| ID | First button | Second button |
| --- | --- | --- |
| `PacifistModeMenuInactiveMsg` | `Swear the oath` | `Not now` |
| `PacifistModeMenuActiveMsg` | `Keep the oath` | `Forsake the oath` |
| `PacifistModeJudgementMsg` | `Accept the Divines' judgement` | `Forsake the oath` |

The first two messages end with the same counter block; the judgement
message has no counters:

    People Killed: %.0f
    Animals Killed: %.0f
    Creatures Killed: %.0f
    Undead Killed: %.0f
    Daedra Killed: %.0f
    Automatons Killed: %.0f

Text before the block:

- `PacifistModeMenuInactiveMsg`:
  `You have not sworn the Oath to Take No Life. While the oath holds, the Divines will judge you if a kill is recorded as yours. Kills on your record now:`
- `PacifistModeMenuActiveMsg`:
  `Your Oath to Take No Life holds. Kills on your record when you swore it:`
- `PacifistModeJudgementMsg`:
  `You have broken the Oath to Take No Life. Accept the Divines' judgement and die, or forsake your oath and live as an oathbreaker.`

If the Creation Kit's text box will not take a line break, put the counters
on one line separated by commas. The order must stay the same.

All other texts are in the controller script and need no records.

### 5. Quest and player alias

1. Object Window → **Character → Quest** → right-click → **New**.
2. ID `PacifistModeQuest`. Leave **Quest Name** empty and add no stages,
   objectives or log entries, so it stays out of the journal. Check
   **Start Game Enabled**. Leave **Run Once** checked. Click **OK**, then open the quest again. The other tabs do not
   work properly until the quest has been created once.
3. **Quest Aliases** tab → right-click → **New Reference Alias**.
   - Alias Name: `PlayerAlias`.
   - Fill Type: **Unique Actor** → `Player`. (Equivalent: **Specific
     Reference**, cell `(any)`, ref `PlayerRef`.)
   - In the alias's **Scripts** box: **Add** →
     `PacifistModePlayerAliasScript`. It has no properties.
   - **OK**.
4. **Scripts** tab → **Add** → `PacifistModeControllerScript`. Leave its
   properties for step 7, since the power does not exist yet.
5. **OK**, then save the plugin.

### 6. Magic effect and lesser power

1. Object Window → **Magic → Magic Effect** → **New**.
   - ID `PacifistModeMenuEffect`, Name `Oath to Take No Life`.
   - Effect Archetype: **Script**. Casting Type: **Fire and Forget**.
     Delivery: **Self**.
   - Flags: check **No Duration**, **No Magnitude**, **No Area**. Leave the
     rest unchecked, including **Hide in UI**: a hidden effect's
     description is not shown in the Magic menu.
   - Magic Item Description:
     `Swear, review or forsake your oath never to take a life.`
   - Scripts → **Add** → `PacifistModeMenuEffectScript` → **Properties** →
     set `Controller` to `PacifistModeQuest`.
2. Object Window → **Magic → Spell** → **New**.
   - ID `PacifistModePower`, Name `Oath to Take No Life`.
   - Type: **Lesser Power**. Casting: **Fire and Forget**. Delivery: **Self**.
   - Effects → right-click → **New** → `PacifistModeMenuEffect`, magnitude 0,
     duration 0.
   - Leave auto-calculate off and cost at 0.

### 7. Fill the controller's properties

Open `PacifistModeQuest` → **Scripts** → `PacifistModeControllerScript` →
**Properties**. **Auto-Fill All** should match every property because the
record IDs equal the property names. Then check each one:

| Property | Value |
| --- | --- |
| `PacifistModePower` | `PacifistModePower` |
| `PacifistModeMenuInactiveMsg` | same-named message |
| `PacifistModeMenuActiveMsg` | same-named message |
| `PacifistModeJudgementMsg` | same-named message |
| `PollInterval` | leave at the default, `1.0` |

Save the plugin and close the Creation Kit.

### 8. Enable it

Enable `PacifistMode.esp` in the load order you test with. The mod's `.pex`
files (three here, a fourth from [MERCY.md](MERCY.md)) stay loose in `Data\Scripts` for PC testing. Packaging for Xbox is a
later step and is not covered here.

To remove it after testing: quit the game, disable the ESP, and move the
`PacifistMode*.pex` files out of `Data\Scripts`. Do not continue a
real playthrough on a save made with the test build.

## If you change a script later

Recompile it in the Papyrus Script Manager. If you add or rename a property,
reopen the record that carries the script and fill it. Script variables
already stored in a save keep their saved values, so start checklist runs
from saves made before the plugin was enabled.
