# Pacifist Mode controller: test checklist

Run this on the PC after the [Creation Kit setup](CONTROLLER.md#creation-kit-setup).
Nothing here has been run yet. Tick boxes only for what you saw yourself.

Use disposable characters and manual saves only. Keep your normal
playthrough out of it. No console commands that change stats or kill
actors; section J uses one console command that does neither.

**The power** means the lesser power *Pacifist Mode* (Magic → Powers, then
the shout/power button). **General Stats** is the in-game Journal → General
Stats → Combat page. **Judged** means: the Pacifist Mode box naming the kill
appears, and the character dies when it is closed.

## Record first

    Date:
    Storefront / Skyrim version / Creation Kit version:
    Load order (other than PacifistMode.esp):
    Commit of the scripts compiled:
    Compiler errors or warnings, and any source changes made to fix them:
    Papyrus logging on? (optional, PC only):

Optional: with Papyrus logging enabled in `Skyrim.ini`, the script writes
`PacifistMode:` lines to the Papyrus log.

## A. Power and Inactive state

Start a new game, or load a save that has never recorded a kill and was made
without this plugin.

- [ ] A1. General Stats shows 0 for all six kill counters. Screenshot.
- [ ] A2. The power is in the Powers list. (New game: note when it appeared.
      Existing save: note whether it was there on first load.)
- [ ] A3. The power shows the "no oath" message with six zeros and the
      buttons **Swear the oath** and **Not now**.
- [ ] A4. **Not now** closes it. The power shows the same message again.
- [ ] A5. The journal's quest list has no entry for the mod, here and after
      swearing in B.
- [ ] A6. Manual save: **Save 0 (no oath, zero kills)**.

## B. Swearing

- [ ] B1. From Save 0: power → **Swear the oath**. The confirmation names
      Pacifist Mode and says no kills are on your record.
- [ ] B2. The power now shows "Your oath of peace holds" with six zeros and
      **Keep the oath** / **Forsake the oath**. **Keep the oath** closes it.
- [ ] B3. Play two minutes without killing. Nothing happens. Manual save:
      **Save A (oath, zero kills)**.
- [ ] B4. On a different disposable character that already has kills (the
      Riverwood wolf character works): the power shows the current
      counters, matching General Stats. **Swear the oath** succeeds and the
      confirmation says earlier kills are not held against the oath.
- [ ] B5. On that character the power shows the counters from the moment of
      swearing. General Stats is unchanged. Manual save:
      **Save A2 (oath, prior kills)**.

## C. Kills not credited to the player

From **Save A**. Do not damage the victim yourself, and do not bring a
follower or summon. Example: lead a wolf to the Riverwood or Whiterun guards.

- [ ] C1. Another NPC kills a hostile. General Stats still shows six zeros.
- [ ] C2. Nothing from the mod. The power still shows the oath holding.
- [ ] C3. Optional, record each separately if tried: a trap kill, a fall, a
      hired follower's kill, a summon's kill. If General Stats goes up, you
      are expected to be judged; if it does not, you must not be.

      Case / General Stats change / mod result:

## D. Kill credited to the player

- [ ] D1. From Save A, kill one animal with an ordinary weapon. A box
      appears that names Pacifist Mode and says you have slain **an
      animal**. Write the delay after the animal's death:
- [ ] D2. The box appeared once. On closing it, the character dies. If it
      does not die, record what happened instead.
- [ ] D3. The game reloads a save by itself, as after any death. Write which
      save it loaded. The power there shows the state that save was written
      with (oath holding, if it was Save A or a later autosave made before
      the kill).
- [ ] D4. General Stats after that reload matches that save. The
      character's own death added nothing to any kill counter.
- [ ] D5. From Save A, kill a person (a bandit). The box says **a person**.
- [ ] D6. If convenient, other kinds: skeleton or draugr (**one of the
      undead**), a creature such as a spider or troll (**a creature**).
      Write the wording seen and which General Stats line rose:
- [ ] D7. From Save A2, kill an animal. Judged in the same way, although
      the counters were not zero when the oath was sworn.

## E. Forsaking and swearing again

- [ ] E1. From Save A: power → **Forsake the oath**. A box confirms it.
- [ ] E2. The power shows the "no oath" message again.
- [ ] E3. Kill an animal. Nothing from the mod. Wait ten seconds.
- [ ] E4. Power → **Swear the oath**. The confirmation mentions earlier
      kills. The power shows Animals Killed 1 as the record at swearing.
- [ ] E5. Kill another animal. Judged.

## F. Duplicates

- [ ] F1. From Save A, kill two enemies as close together as you can (two
      wolves from one pack). Exactly one box and one death. Write the
      wording (it may say "2 animals" or "an animal"):
- [ ] F2. From Save A, kill a rabbit. Exactly one box, even though the game
      may also raise Bunnies Slaughtered. Write both General Stats values:
- [ ] F3. From Save A, use the power several times quickly, including while
      a message is closing. At most one message at a time, the oath still
      holds, no judgement.
- [ ] F4. From Save 0, swear, then use the power: it shows the oath holding,
      and only one confirmation appeared.

## G. Reload with the oath intact

- [ ] G1. After a judgement and death, load **Save A** by hand. No reminder.
      The power shows the oath holding with six zeros.
- [ ] G2. Wait a minute. Nothing happens.
- [ ] G3. Kill an animal. Judged. This shows monitoring resumed after the
      load.
- [ ] G4. Load **Save 0**. The power shows "no oath".
- [ ] G5. Quit to desktop. Start the game, load **Save A**, kill an animal.
      Judged.

## H. Broken saves

A normal judgement ends in death, so a Broken save has to be made on
purpose. Open `PacifistModeQuest` in the Creation Kit, set the controller's
`SmiteOnFailure` to `False`, save the plugin.

- [ ] H1. Load Save A and kill an animal. The box names Pacifist Mode and
      the animal and says the oath is broken. The character lives. (If the
      character dies anyway, the property value stored in the save won;
      note it, skip to I, and use the save from I1 for H3–H6.)
- [ ] H2. Kill another animal. Nothing more happens. Manual save:
      **Save B (broken)**. Set `SmiteOnFailure` back to `True` and save the
      plugin.
- [ ] H3. Load Save B. A corner notification says the oath is broken. The
      character is not killed.
- [ ] H4. The power shows "You broke your oath" with the counters from the
      moment it broke (Animals Killed 1, not 2), and **Swear the oath anew**.
- [ ] H5. Quit to desktop, start the game, load Save B. H3 and H4 hold.
- [ ] H6. **Swear the oath anew**, then kill an animal. Judged.

## I. Kill recorded just before a save

Hard to hit; record it as not reproduced if you cannot.

- [ ] I1. From Save A, quicksave at the instant a killing blow lands, so the
      save is written before the box appears. Load that quicksave. A box
      says the oath was broken before the save was made.
- [ ] I2. The character is **not** killed after loading, and there is no
      repeating death-and-reload loop. The power shows the oath as broken.

## J. Judgement while the player cannot die (PC console)

`setessential 7 1` flags the player's actor base as Essential;
`setessential 7 0` clears it. Neither changes a stat. Run this on a
throwaway copy and do not keep the saves.

- [ ] J1. Load Save A. Open the console, enter `setessential 7 1`, close it.
- [ ] J2. Kill an animal. The judgement box appears. On closing it the
      character does not die. Note anything odd (kneeling, staggering).
- [ ] J3. The power says judgement has not reached you yet. It offers no
      way to swear again.
- [ ] J4. Console: `setessential 7 0`. The character dies within a couple of
      seconds without another box.
- [ ] J5. Repeat J1–J3, then make a manual save and load it. The reminder
      says the oath is broken; the character is not killed, even after
      `setessential 7 0`. (Known loophole, see the controller document.)
- [ ] J6. Optional: repeat J1–J4 with `tgm` (god mode) instead of
      `setessential`. This case is not detected by the script; record what
      happens.

## K. Nothing was altered

- [ ] K1. At no point did a General Stats counter go down or reset, other
      than by loading an earlier save.
- [ ] K2. Every save is still present and loads. The mod created none.
- [ ] K3. The mod never closed the game or sent it to the main menu. The
      only reloads were Skyrim's own after a death.

## Results

    Passed:
    Failed (item, what happened, screenshot):
    Not run / not reproduced:
    Measured delay before the judgement box (D1):
    Notes for Xbox follow-up:

A failed item is useful. Record what you saw rather than retrying until it
passes. None of this covers Xbox, the Alduin finale, or the optional rules.
