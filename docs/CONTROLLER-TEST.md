# Pacifist Mode controller: test checklist

Run this on the PC after the [Creation Kit setup](CONTROLLER.md#creation-kit-setup).
Nothing here has been run yet. Tick boxes only for what you saw yourself.

Use disposable characters and manual saves only. Keep your normal
playthrough out of it. No console commands that change stats or kill actors.

**The power** means the lesser power *Pacifist Mode* (Magic → Powers, then
the shout/power button). **General Stats** is the in-game Journal → General
Stats → Combat page.

## Record first

    Date:
    Storefront / Skyrim version / Creation Kit version:
    Load order (other than PacifistMode.esp):
    Commit of the scripts compiled:
    Compiler errors or warnings, and any source changes made to fix them:
    Papyrus logging on? (optional, PC only):

Optional: with Papyrus logging enabled in `Skyrim.ini`, the script writes
`PacifistMode:` lines to the Papyrus log on activation, refusal and failure.

## A. Zero-kill character: power and Inactive state

Start a new game, or load a save that has never recorded a kill and was made
without this plugin. A new character just after leaving Helgen with no kills
is fine, if General Stats shows zero in all six counters.

- [ ] A1. General Stats shows 0 for People, Animals, Creatures, Undead,
      Daedra and Automatons Killed. Screenshot.
- [ ] A2. The power is in the Powers list. (New game: note when it appeared.
      Existing save: note whether it was there on first load.)
- [ ] A3. Using the power shows the inactive message with six zeros and the
      buttons **Begin Pacifist Mode** and **Cancel**.
- [ ] A4. **Cancel** closes it. Using the power again shows the same message.
- [ ] A5. The journal's quest list has no entry for the mod, here and
      after activation in C.
- [ ] A6. Make a manual save here. Call it **Save 0 (Inactive, clean)**.

## B. Activation refused on a character with kills

Use a different disposable save that already has at least one recorded kill
(the Riverwood wolf test character works), with the plugin enabled.

- [ ] B1. The power shows the inactive message with counters that match
      General Stats.
- [ ] B2. **Begin Pacifist Mode** shows the "cannot begin" message with the
      same counters.
- [ ] B3. Using the power again still shows the inactive message. The state
      did not change.
- [ ] B4. General Stats is unchanged from before B1.

## C. Activation

Load **Save 0**.

- [ ] C1. Power → **Begin Pacifist Mode** shows the "now active" message.
- [ ] C2. Using the power again shows the active message with six zeros.
- [ ] C3. Play for two minutes without killing anything (walk, talk, open
      containers). No failure message. The power still shows active.
- [ ] C4. Make a manual save. Call it **Save A (Active, clean)**.

## D. Kills not credited to the player

From **Save A**. Do not damage the victim yourself, and do not bring a
follower or summon. Example: lead a wolf to the Riverwood or Whiterun guards
and let them kill it.

- [ ] D1. Another NPC kills a hostile. General Stats still shows six zeros.
- [ ] D2. No failure message. The power shows active with six zeros.
- [ ] D3. Optional, record each separately if tried: a trap kill, a fall, a
      hired follower's kill, a summon's kill. For each, write what General
      Stats shows and what the mod did. If General Stats goes up, the mod is
      expected to fail the run; if it does not go up, the mod must not fail.

      Case / General Stats change / mod result:

## E. Kill credited to the player

From **Save A**. Kill one animal yourself with an ordinary weapon.

- [ ] E1. The failure message appears. Estimate the delay after the
      animal's death and write it down:
- [ ] E2. The failure message shows Animals Killed 1 and zero elsewhere.
- [ ] E3. The message appeared once.
- [ ] E4. On closing the message, the character dies. If it does not die,
      record that and what happened instead.
- [ ] E5. The game reloads a save by itself, as after any death. Write
      which save it loaded and what the power shows there. Expected: the
      state that save was written with (Active and six zeros if it was
      Save A or a later clean autosave).
- [ ] E6. No kill counter in General Stats changed because of the
      character's own death.

### Making a Failed save for F and H

A Failed save can no longer be made by hand after a normal failure, because
the character dies. Make one for sections F and H like this:

- [ ] E7. Open `PacifistModeQuest` in the Creation Kit, set the controller's
      `SmiteOnFailure` property to `False`, save the plugin. Load **Save A**
      (if the state still smites, the saved property value won; note it and
      use I1 instead). Kill an animal: the failure message appears and the
      character lives.
- [ ] E8. Using the power shows the same failure message. It does not offer
      to begin again.
- [ ] E9. Make a manual save. Call it **Save B (Failed)**. Do F1 and F2
      now, then set `SmiteOnFailure` back to `True` and save the plugin.

## F. Duplicates and further kills

- [ ] F1. Still in the Failed game from E9: kill a second animal. No new
      failure message appears. Wait ten seconds to be sure.
- [ ] F2. The power still shows the original failure counters (Animals
      Killed 1), while General Stats now shows 2. This is expected: the
      message shows the counters at the moment of failure.
- [ ] F3. Load **Save A**. Kill two enemies as close together as you can
      (for example two wolves from one pack). Exactly one failure message
      and one death.
- [ ] F4. Load **Save A**. Kill a rabbit. Exactly one failure message, even
      though the game may also raise Bunnies Slaughtered. Write what General
      Stats shows for both counters:
- [ ] F5. Load **Save A**. Use the power several times quickly, including
      while a message is closing. At most one message at a time, the state
      stays active, and no failure appears.
- [ ] F6. Load **Save 0**. Choose **Begin Pacifist Mode**, then use the
      power and confirm it shows active, not the begin menu. Only one "now
      active" message appeared.

## G. Reload before failure

- [ ] G1. After a failure and death, load **Save A**. No failure reminder. The
      power shows active with six zeros. General Stats shows six zeros.
- [ ] G2. Wait a minute. Still active.
- [ ] G3. Kill an animal. The run fails again. This shows monitoring
      resumed after the load.
- [ ] G4. Load **Save 0**. The power shows inactive with the begin button.
- [ ] G5. Quit to desktop. Start the game and load **Save A**. The power
      shows active. Kill an animal: the run fails.

## H. Reload after failure

- [ ] H1. Load **Save B**. The reminder "this run has failed" appears as a
      notification in the corner.
- [ ] H2. The power shows the failure message with the counters from E7.
      The character is not killed, on load or on using the power.
- [ ] H3. Kill something. No new failure message and no death.
- [ ] H4. Quit to desktop. Start the game and load **Save B**. H1 and H2
      hold again.
- [ ] H5. Save the Failed game to a new slot, load that new save. It is
      still Failed.

## I. Kill recorded just before a save

This one is hard to hit; record it as not reproduced if you cannot.

- [ ] I1. From **Save A**, quicksave at the instant a killing blow lands, so
      the save is written before the failure message appears. Load that
      quicksave. Either it already reads Failed, or it fails within a couple
      of seconds of loading. It must not stay active with a non-zero counter.
- [ ] I2. In that case the character is **not** killed after loading, and
      there is no repeating death-and-reload loop.

## J. Nothing was altered

- [ ] J1. At no point did a General Stats counter go down or reset, other
      than by loading an earlier save.
- [ ] J2. Saves 0, A and B and every other save are still present and load.
      The mod created no saves of its own.
- [ ] J3. The game was never closed or sent to the main menu by the mod.
      The only reloads were Skyrim's own after a death.

## Results

    Passed:
    Failed (item, what happened, screenshot):
    Not run / not reproduced:
    Measured failure delay (E1):
    Notes for Xbox follow-up:

A failed item is useful. Record what you saw rather than retrying until it
passes. None of this covers Xbox, the Alduin finale, or the optional rules.
