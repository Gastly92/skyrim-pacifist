# First PC session: find out what protects Alduin

This is the hands-on companion to the [implementation plan](PLAN.md). The
first session is read-only: get the editor working and identify what to test.
You don't need to install an Xbox build, set up SKSE, or replay the campaign
to finish this session.

## Verification scope for the first release

The maintainer has already completed the pre-Alduin main-quest route without
a credited kill in vanilla, and reports other pacifist players have done it
too. Treat that as evidence about vanilla, not as a test of the mod. The
first release does **not** require replaying unmodified quests end to end.
Test the tracker, the Alduin fix, and any earlier quest the mod actually
changes. Prefer an Alduin-only encounter patch if it works.

## 1. Open the Creation Kit

1. On the Windows PC, confirm Skyrim Special Edition launches. If you have the
   Anniversary Upgrade, use the same Special Edition Creation Kit. Record
   your storefront, exact game version, and any enabled mods or Creations.
   Keep your normal playthrough and its load order untouched.
2. If your copy is on Steam, install the free
   [Skyrim Special Edition: Creation Kit](https://store.steampowered.com/app/1946180/)
   and launch it there. The Steam listing requires the PC version of Skyrim
   Special Edition. If the editor can't find the game, stop and note the
   storefront and exact error; don't copy game files or change installs to
   get past the first launch.
3. In the Creation Kit, open **File → Data**. Double-click **Skyrim.esm** to
   check it, leave **Set as Active File** alone, then click **OK**. Wait for
   the data to load. For this initial pass you only need the base master;
   inspecting a modded load order is a separate pass.
4. If the **Object Window** is hidden, show it from the **View** menu. If the
   editor fails to load, capture the error. Don't save or clean a master.

## 2. Inspect Dragonslayer and Sovngarde without editing them

1. In the Object Window, select **Character → Quest** and filter by
   **`MQ305`**. Open the record whose Editor ID is exactly `MQ305`
   (**Dragonslayer**), rather than another result sharing its prefix.
2. Open **Quest Aliases**. Look for the alias that points to the encounter's
   Alduin. Write down the alias name, how it fills, and any **Protected** or
   **Essential** flags actually set on it. If it points to a specific actor
   reference, note that reference and its base actor separately. Capture the
   alias list and the pertinent alias's settings. Do not change a checkbox.
3. Look at **Quest Stages** and note where the encounter is set up and where
   defeat is handled. Record names of scripts or fragments that look
   relevant; if the source isn't available, write “source not inspected.”
   Don't infer the killing-blow rule from a stage number or script name.
4. Close the quest without saving. Repeat for **`MQ304`** (**Sovngarde**).
   Look for prior setup or aliases that may affect the same encounter. An actor
   can be protected by a quest alias even if its base record isn't protected.
   If you can't identify the alias yet, say so rather than guessing. An
   optional [xEdit](https://tes5edit.github.io/docs/) pass can help follow
   references and compare overrides without changing the game.
5. Open the confirmed base actor in the editor and record its Protected and
   Essential flags separately. If you see neither, record that too; it does
   not rule out alias or script effects. Close the editor without saving.

**Good stopping point:** You can open both quests and have a screenshot or
notes for the Alduin reference and alias, plus the PC game version and
storefront. A screenshot of the alias settings alone is enough to pick up the
investigation later. No game changes should exist yet.

## PC inspection results (2026-12-17)

Read-only inspection of `Skyrim.esm` in the Special Edition Creation Kit.
No plugin was saved and no gameplay was run.

- `MQ304` (`Alduin1`) and `MQ305` (`Alduin`) both point to
  `MQ304AlduinREF` (`0004E9BD`), whose base actor is `MQ304Alduin`
  (`0004E9BC`). Neither alias has Protected or Essential checked.
- The encounter actor shows Invulnerable checked and Protected unchecked.
  Its `AlduinBase` template shows Essential checked and Protected
  unchecked. Leave both actor records and the shared template unchanged.
- **`MQ305` stage 120 enables Protected at fight setup.** The fragment
  calls `SetEssential(false)`, `SetProtected(true)`, and
  `SetNoBleedoutRecovery(true)` on or through the encounter actor.
- **Alduin's death triggers the outro.** The `MQ305` Alduin alias has
  `defaultsetstagealiasscript` configured with `TriggerType = 1`
  (`OnDeath`), `stage = 190`, and the default prerequisite value.
  Stage 190 starts the outro and marks Alduin's reference destroyed.
  `MQ304AlduinScript` is attached to the earlier alias; its source and
  the heroes' combat logic were not inspected.

## PC gameplay results (2026-12-17)

**The protection-only change let the heroes finish Alduin without adding a
player kill, and the normal outro and Tsun's return to Skyrim still worked.**

- **Counter probe:** On a disposable Riverwood test character, two
  player-killed wolves raised Animals Killed from 0 to 2 in both the
  Papyrus popup and General Stats. Reloading the pre-kill save restored 0
  in the popup. The probe was report-only; it did not enforce Pacifist Mode.
- **Shared finale baseline:** Both runs loaded the same manual save at
  Skuldafn's open portal, before entering Sovngarde. It was prepared on
  Windows Steam Skyrim Special Edition from save 16 of the
  [Vanilla Saves collection](https://www.nexusmods.com/skyrimspecialedition/mods/123158?tab=files),
  then progressed through Skuldafn. It was a disposable level-1 fixture
  with ordinary steel gear, added healing potions, +400 Health, and +300
  Stamina. The exact game/Creation Kit build and difficulty were not
  independently recorded. The baseline already had credited kills.
- **Vanilla encounter:** The heroes dealt all damage up to bleedout; the
  player used Dragonrend but did not attack Alduin until the finisher.
  The heroes brought him to bleedout without changing any player kill
  counter. The player then landed the finishing blow.
- **Patched encounter:** The only intentional encounter change was replacing
  `SetProtected(true)` with `SetProtected(false)` in the `MQ305` stage 120
  fragment. The heroes defeated Alduin without bleedout or a player attack.
  The outro played and Tsun returned the player to Skyrim.

| Checkpoint | People | Animals | Creatures | Undead | Daedra | Automatons |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Pre-portal, both runs | 1 | 6 | 2 | 27 | 0 | 0 |
| Vanilla: bleedout, before player finisher | 1 | 6 | 2 | 27 | 0 | 0 |
| Vanilla: after player finisher | 1 | 6 | 3 | 27 | 0 | 0 |
| Vanilla: returned to Skyrim | 1 | 6 | 3 | 27 | 0 | 0 |
| Patched: after hero-only defeat | 1 | 6 | 2 | 27 | 0 | 0 |
| Patched: returned to Skyrim | 1 | 6 | 2 | 27 | 0 | 0 |

The finale readings above are from screenshots of the probe popup. This
demonstrates **zero additional credited kills in the patched PC segment**,
not a zero-kill campaign, a packaged release, Xbox behavior, or persistence
of Pacifist Mode itself. An unboosted zero-kill baseline and the release
checks below are still pending.

For a local repeat, back up any existing loose `.psc` or `.pex` for
`QF_MQ305_00046EF2`, and finish the vanilla controls before compiling the
patch. In this Creation Kit session, **File → Save** in the separate
Papyrus editor was needed for the probe fragment to compile. To restore
the tested vanilla setup, quit the game, disable the experiment ESP if
present, and move the experiment's loose `Data/Scripts/QF_MQ305_00046EF2.pex`
out of `Data`; disabling the ESP alone does not remove the loose script.
Restore any original files you backed up and reload the untouched baseline.

## 3. Prepare a safe test save

- Keep a separate, unmodified manual save from before the **earliest** quest
  or fragment identified above that sets up the encounter. A save in
  Sovngarde, or even one just before entering it, may already be too late.
  Label a copy as the shared baseline and keep any late pre-fight save only
  for quick iteration. Never overwrite the baseline or your normal save.
- If you don't have an early save, still finish the editor inspection. Once
  you know where setup starts, use a compatible, clean pre-setup save if one
  is available, or prepare a disposable test fixture. Record its source,
  game version, load order and starting stats. Reject it for the Alduin
  comparison if it skips the setup we need to test. A fresh playthrough is
  a fallback for obtaining a usable baseline, not a required test of all
  earlier quests.
- Use the same game version and load order for every trial except the
  experiment plugin, keeping separate saves for each trial.

## 4. Speed up a disposable PC run without changing damage

You don't need a save for sections 1–2. When you move on to gameplay, start a
separate PC test character if you need one, or use a suitable pre-setup
save as described above. A debug jump can help isolate a bug, but cannot
validate any setup it skipped. Never skip into the fight for the comparison
below.

1. To get through the earlier quests faster, use the in-game difficulty
   setting if you want. For the comparison, choose and record one difficulty
   **before** making the shared baseline. Don't change it between trials.
2. If you keep dying, use ordinary armor, blocking, or healing first. For a
   quicker debug setup, open the PC console with `~` (key varies by keyboard)
   and run `player.modav health 200` **once** on the disposable character.
   This adds 200 max Health without leveling the character or directly
   changing outgoing damage. Check the Health total in the Skills menu
   before and after, then heal if needed. Use the smallest boost that lets
   you stay in the fight. Don't run the command again on a reload; it adds
   to the existing value.
3. Save a new copy with the chosen Health and difficulty **before** the
   earliest relevant quest starts. Use copies of that same baseline for
   all three trials. Record character level, max Health, difficulty,
   equipped gear and any active effects. Use the same ordinary gear and
   avoid damage-changing buffs. The difference between the two hero-only
   trials should be the protection patch, not the test character.
4. Don't use god mode, one-hit weapons, level or damage changes, instant-kill
   commands, actor edits other than the protection-only patch, or forced quest
   stages. In hero-only trials, don't contribute damage, including through
   summons, damaging shouts, or followers you brought yourself. Use the
   required quest mechanics and let the three Sovngarde heroes fight.
   In the player-finisher control, use an ordinary weapon for the final hit.

A boosted run can verify whether a change is worth pursuing. It does **not**
count as proof of a clean campaign or an Xbox test. Keep the boosted and
unboosted saves clearly labeled. The released mod won't grant this boost.

## 5. First experiment, after the read-only pass

Build a **report-only** vanilla Papyrus monitor in a separate test plugin
(e.g. `PacifistStatProbe.esp`). Read and log the
[documented kill counters](https://papyrus.bellcube.dev/skyrimse/script/game/function/querystat/).
On a throwaway save, confirm a known player-credited kill changes the log
and the in-game stats, and that reloading the pre-kill save restores the
earlier reading. Do not change counters or trigger a game-over screen.
This probe does not require a Sovngarde save.

Then run these trials from separate copies of the shared baseline:

| Trial | What to check |
| --- | --- |
| Vanilla encounter, heroes only | Can the heroes finish Alduin if the player only helps with quest mechanics and doesn't deal a finishing blow? Record if the fight stalls. |
| Vanilla encounter, player finisher | Complete the fight as the player. Compare the General Stats screen and logged counters to see what Skyrim actually credits. |
| Protection-only patch, heroes only | In a disposable local patch, change only `SetProtected(true)` to `SetProtected(false)` in the `MQ305` stage 120 fragment. Keep the existing `SetEssential(false)`, bleedout recovery setting, hero AI, and stage 190 unchanged. Check whether a hero finishes the fight, the quest completes, and Tsun can return the player to Skyrim. |

“Vanilla encounter” can include the report-only monitor, but no encounter
overrides. Keep General Stats screenshots and matching logged counters at
baseline, after defeat, and after returning to Skyrim. Note who dealt the
finishing blow, active aliases, and the last confirmed quest stage. If
vanilla player finishes also show zero, reconcile the UI, log and known-kill
control before interpreting the patched result. No forcing quest stages,
changing kill stats, or publishing a Creations test build in this spike.

## 6. What counts as a pass

- **Monitor:** On a throwaway save, record the in-game General Stats and
  queried counters before and after one ordinary kill you perform. Confirm
  the expected increase, then load the pre-kill save and confirm it is gone.
  Also observe a defeat by an unrelated NPC and confirm the monitor agrees
  with the game in that case. Run these controls outside the shared Alduin
  baseline. If the screen and logger disagree, fix the measurement before
  interpreting any zero.
- **Comparable trials:** For each trial, capture the same checkpoints:
  before encounter initialization, after setup/before combat, immediately
  after defeat, and after Tsun returns you to Skyrim. Give stats time to settle
  before the final reading. If the heroes stall or the quest won't progress,
  record the last stage, active aliases, remaining health, and what happened.
  Do not treat a stall, crash, or missing reading as a zero-kill success.
- **Alduin route:** In the protection-only trial, see one of the three heroes
  land the final blow without player damage. The normal finale must play,
  the quest must complete, and the return to Skyrim must work. All monitored
  player kill counters must stay at their starting values and agree with
  the in-game display. Compare the player-finisher control too; if it also
  reads zero, explain the discrepancy or confirm it is vanilla behavior
  before claiming the patch changed kill attribution.
- **First release:** On PC, use the actual mod to confirm that a credited
  kill fails the Pacifist Mode run, a non-credited defeat does not, and that loading
  before or after failure restores the correct state. Test optional crime
  rules and lockpicking behavior if shipped. Reproduce the successful
  Alduin trial without a Health boost or any shortcut that skips the quest
  setup. Start from a zero-kill pre-setup baseline, complete the finale and
  return to Skyrim with zero credited kills. On a real Xbox with the
  packaged build, verify installation, activation, failure and reload,
  and the same zero-kill finale. **On both PC and Xbox, verify Pacifist Mode
  stays Active throughout the finale and after Tsun returns you to Skyrim.**
  Record the run state before the fight, after defeat, and after the return.
  A reset or deactivation is a failed check even if the kill counters are
  still zero. If an earlier quest or shared record is
  changed, test its affected behavior too; don't replay unrelated quests.
  Keep screenshots and test notes and distinguish prior vanilla evidence
  from mod-enabled results. A fresh end-to-end mod-enabled run is optional
  unless we want to claim we've performed one.

### Copyable notes

    Storefront / Skyrim version / Creation Kit version:
    Enabled mods and Creations:
    Character level / max Health / difficulty / gear / boosts:
    Boosted debug run or clean validation:
    Shared baseline save (location and active quest):
    MQ304 Alduin-related alias and setup:
    MQ305 Alduin reference / base actor:
    Base Protected / Essential:
    Alias Protected / Essential:
    Suspected setup / defeat stage and source checked:
    Trial / finishing actor / quest result / return to Skyrim:
    General Stats and logged kill counters at each checkpoint:
    Screenshots / unresolved questions:
