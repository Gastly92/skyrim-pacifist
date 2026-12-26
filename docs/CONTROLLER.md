# Pacifist Mode controller

This is milestone 2 of the [plan](PLAN.md): the vanilla Papyrus controller
that tracks the six kill counters and keeps the run state. It does not
include the Alduin patch or the optional crime and weapon rules.

## Status

| Item | State |
| --- | --- |
| Papyrus sources in [`papyrus/`](../papyrus) | Written. **Not compiled.** No Papyrus compiler was available where they were written. |
| `PacifistMode.esp` | **Does not exist yet.** It can only be made in the Creation Kit on the PC, following the steps below. |
| Runtime behavior on PC | **Not tested.** Use the [test checklist](CONTROLLER-TEST.md). |
| Xbox | **Not built, not tested.** The scripts use only vanilla calls, so nothing in them is known to be PC-only. That is a design claim, not a test result. |

Expect the first compile to report something to fix. Paste the compiler
output into the PR and it can be corrected from there.

### What needs the PC

- Compiling the three scripts.
- Creating the plugin and its records (sections 2–7 below).
- Every item in the test checklist.

Everything else (sources, these instructions, the checklist) can be reviewed
and changed from a phone.

## How it behaves

- **Counters:** People, Animals, Creatures, Undead, Daedra and Automatons
  Killed, read with `Game.QueryStat`. The script only reads them.
- **State:** One value stored in the quest script, so it is saved in each
  save: Inactive, Active or Failed. A save always loads with the state it
  was written with.
- **Menu:** The player gets a lesser power, **Pacifist Mode**. Using it shows
  the state and the six counters. While Inactive it offers to begin.
- **Activation:** Allowed only when all six counters read zero. Otherwise it
  is refused, the counters are shown, and the state stays Inactive. The
  baseline is stored at activation and is never replaced afterwards.
- **Monitoring:** One `RegisterForSingleUpdate` loop on the quest, running
  only while Active. The default interval is 1 second (`PollInterval`).
  Registering again replaces the pending update, so loops cannot stack.
- **Failure:** On the first counter above its baseline, the script sets
  Failed, stores the counters it read, and stops the loop. Only then does it
  show the failure box. Later kills do nothing more. The box shows all six
  counters as read at failure; with a zero baseline, every non-zero line is
  an offending counter.
- **Smiting:** When the failure is found during play, closing the failure
  box kills the player (`SmiteOnFailure`, on by default). Skyrim then
  reloads the latest save by itself, as after any death. If that save was
  Active and clean, the run simply continues from there. The mod does not
  choose, write or delete a save. Whether `Kill()` works on the player in
  every situation (for example while a scene makes the player essential) is
  untested.
- **No smiting on load:** If the failure is found while loading a save (the
  kill was recorded just before the save was written), the run becomes
  Failed and the box is shown, but the player is not killed. Otherwise the
  game would reload that same save after the death and repeat it without
  end. A save that is already Failed never smites either.
- **Quest log:** `PacifistModeQuest` has no name, stages, objectives or log
  entries, so it should not appear in the journal. Untested.
- **Reload:** The player alias's `OnPlayerLoadGame` asks the controller to
  reconcile. Active: compare against the stored baseline at once, then
  restart the loop. Failed: stop the loop and show a short reminder.
  Inactive: nothing. The pending update is also stored in the save, so the
  loop should continue after a load even if the alias event is not delivered.
- **Never:** change a stat, delete or write a save, force-quit, or move from
  Failed or Active back to Inactive.

Not in this milestone: a way to abandon an Active run (load an earlier save
instead), a victory check, tracked-stat events, crime or weapon rules, and
the `MQ305` change.

Detection is by polling, so it is not instant. Measure the delay in the
checklist before describing it.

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

Object Window → **Miscellaneous → Message** → right-click → **New**, six
times. Leave **Owner Quest** empty. `%.0f` is typed literally; the script
fills each one with a counter, in the order shown.

| ID | Message Box | Title | Buttons |
| --- | --- | --- | --- |
| `PacifistModeMenuInactiveMsg` | checked | Pacifist Mode | `Begin Pacifist Mode` (first), `Cancel` (second) |
| `PacifistModeNotCleanMsg` | checked | Pacifist Mode | none (default OK) |
| `PacifistModeStartedMsg` | checked | Pacifist Mode | none |
| `PacifistModeStatusActiveMsg` | checked | Pacifist Mode | none |
| `PacifistModeFailedMsg` | checked | Pacifist Mode | none |
| `PacifistModeFailedReminderMsg` | **unchecked** | (empty) | none |

The button order on the first message matters: `Begin Pacifist Mode` must be
the first button in the list.

Message text. The counter block is the same in the four messages that use it:

    People Killed: %.0f
    Animals Killed: %.0f
    Creatures Killed: %.0f
    Undead Killed: %.0f
    Daedra Killed: %.0f
    Automatons Killed: %.0f

- `PacifistModeMenuInactiveMsg`:
  `Pacifist Mode is inactive. It can begin only if every kill counter is zero.`
  then the counter block.
- `PacifistModeNotCleanMsg`:
  `Pacifist Mode cannot begin. This character already has recorded kills.`
  then the counter block.
- `PacifistModeStartedMsg`:
  `Pacifist Mode is now active. The run fails if any kill counter increases.`
- `PacifistModeStatusActiveMsg`:
  `Pacifist Mode is active.` then the counter block.
- `PacifistModeFailedMsg`:
  `Pacifist Mode failed. A kill was recorded, and the gods have passed judgement. Counters when the run failed:`
  then the counter block, then
  `Load an earlier save or start a new game to try again.`
- `PacifistModeFailedReminderMsg`:
  `Pacifist Mode: this run has failed.`

If the Creation Kit's text box will not take a line break, put the counters
on one line separated by commas. The order must stay the same.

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
   - ID `PacifistModeMenuEffect`, Name `Pacifist Mode`.
   - Effect Archetype: **Script**. Casting Type: **Fire and Forget**.
     Delivery: **Self**.
   - Flags: check **No Duration**, **No Magnitude**, **No Area**,
     **Hide in UI**. Leave the rest unchecked.
   - Scripts → **Add** → `PacifistModeMenuEffectScript` → **Properties** →
     set `Controller` to `PacifistModeQuest`.
2. Object Window → **Magic → Spell** → **New**.
   - ID `PacifistModePower`, Name `Pacifist Mode`.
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
| `PacifistModeNotCleanMsg` | same-named message |
| `PacifistModeStartedMsg` | same-named message |
| `PacifistModeStatusActiveMsg` | same-named message |
| `PacifistModeFailedMsg` | same-named message |
| `PacifistModeFailedReminderMsg` | same-named message |
| `PollInterval` | leave at the default, `1.0` |
| `SmiteOnFailure` | leave at the default, `True` |

Save the plugin and close the Creation Kit.

### 8. Enable it

Enable `PacifistMode.esp` in the load order you test with. The three `.pex`
files stay loose in `Data\Scripts` for PC testing. Packaging for Xbox is a
later step and is not covered here.

To remove it after testing: quit the game, disable the ESP, and move the
three `PacifistMode*.pex` files out of `Data\Scripts`. Do not continue a
real playthrough on a save made with the test build.

## If you change a script later

Recompile it in the Papyrus Script Manager. If you add or rename a property,
reopen the record that carries the script and fill it. Script variables
already stored in a save keep their saved values, so start checklist runs
from saves made before the plugin was enabled.
