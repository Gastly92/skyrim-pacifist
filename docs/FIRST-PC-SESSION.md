# First PC session: find out what protects Alduin

This is the hands-on companion to the [implementation plan](PLAN.md). The
first session is read-only: get the editor working and identify what to test.
You don't need to install an Xbox build, set up SKSE, or replay the campaign
to finish this session.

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

## 3. Prepare a safe test save

- Keep a separate, unmodified manual save from before the **earliest** quest
  or fragment identified above that sets up the encounter. A save in
  Sovngarde, or even one just before entering it, may already be too late.
  Label a copy as the shared baseline and keep any late pre-fight save only
  for quick iteration. Never overwrite the baseline or your normal save.
- If you don't have an early save, still finish the editor inspection. Don't
  replay the campaign just to open these records. Create a new disposable
  test playthrough when the test plugin and baseline requirements are known.
- Use the same game version and load order for every trial except the
  experiment plugin, keeping separate saves for each trial.

## 4. First experiment, after the read-only pass

This is the next implementation step, not something to do on the first
editor visit. Build a **report-only** vanilla Papyrus monitor for the
[documented kill counters](https://papyrus.bellcube.dev/skyrimse/script/game/function/querystat/)
and confirm it can detect a known player-credited kill on a disposable save.
Verify the monitor without changing counters or triggering a game-over screen.

Then run these trials from separate copies of the shared baseline:

| Trial | What to check |
| --- | --- |
| Vanilla encounter, heroes only | Can the heroes finish Alduin if the player only helps with quest mechanics and doesn't deal a finishing blow? Record if the fight stalls. |
| Vanilla encounter, player finisher | Complete the fight as the player. Compare the General Stats screen and logged counters to see what Skyrim actually credits. |
| Protection-only patch, heroes only | Clear only the effective Protected flag in a disposable test plugin. Preserve Essential and all encounter scripts. See whether a hero finishes the fight, the quest completes, and Tsun can return the player to Skyrim. |

“Vanilla encounter” can include the report-only monitor, but no encounter
overrides. Keep General Stats screenshots and matching logged counters at
baseline, after defeat, and after returning to Skyrim. Note who dealt the
finishing blow, active aliases, and the last confirmed quest stage. If
vanilla player finishes also show zero, reconcile the UI, log and known-kill
control before interpreting the patched result. No forcing quest stages,
changing kill stats, or publishing a Creations test build in this spike.

### Copyable notes

    Storefront / Skyrim version / Creation Kit version:
    Enabled mods and Creations:
    Shared baseline save (location and active quest):
    MQ304 Alduin-related alias and setup:
    MQ305 Alduin reference / base actor:
    Base Protected / Essential:
    Alias Protected / Essential:
    Suspected setup / defeat stage and source checked:
    Trial / finishing actor / quest result / return to Skyrim:
    General Stats and logged kill counters at each checkpoint:
    Screenshots / unresolved questions:
