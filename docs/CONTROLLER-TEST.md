# Pacifist Mode controller: test checklist

> **Superseded (2026-12-30).** Use the checklist in
> [OATHS.md](OATHS.md#test-checklist). This one describes the first version of
> the life oath; its results are kept as the record.

Run this on the PC after the [Creation Kit setup](CONTROLLER.md#creation-kit-setup).
Part of it has been run: see [Results so far](#results-so-far-2026-12-26),
which also says which source revision each result belongs to. Tick boxes
only for what you saw yourself.

Use disposable characters and manual saves only. Keep your normal
playthrough out of it. No console commands that change stats or kill
actors; section I uses one console command that does neither.

**The power** means the lesser power *Oath to Take No Life* (Magic → Powers, then
the shout/power button). **General Stats** is the in-game Journal → General
Stats → Combat page. **Judged** means: the box naming the oath and the kill
appears, followed by the choice box (**Accept the Divines' judgement** /
**Forsake the oath**). Unless an item says otherwise, accept, and expect the
character to die.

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
      the oath and speaks of clean hands and a pure oath.
- [ ] B2. The power now shows "Your Oath to Take No Life holds" with six zeros and
      **Keep the oath** / **Forsake the oath**. **Keep the oath** closes it.
- [ ] B3. Play two minutes without killing. Nothing happens. Manual save:
      **Save A (oath, zero kills)**.
- [ ] B4. On a different disposable character that already has kills (the
      Riverwood wolf character works): the power shows the current
      counters, matching General Stats. **Swear the oath** succeeds and the
      confirmation speaks of blood on your hands and gives the number of
      kills on record, equal to the six General Stats lines added up.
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
      appears that names the oath and says you have slain **an
      animal**. Write the delay after the animal's death:
- [ ] D2. On closing it, the choice box appears once.
- [ ] D3. **Accept the Divines' judgement**: the character dies. If it does
      not die, record what happened instead.
- [ ] D4. The game reloads a save by itself, as after any death. Write which
      save it loaded. The power there shows the state that save was written
      with (oath holding, if it was Save A or a later autosave made before
      the kill).
- [ ] D5. General Stats after that reload matches that save. The
      character's own death added nothing to any kill counter.
- [ ] D6. From Save A, kill an animal and choose **Forsake the oath**. A box
      confirms it. The character lives. The power shows "no oath". Killing
      again brings no judgement.
- [ ] D7. Continue from D6: swear again. The power shows the current
      counters as the record at swearing. Kill an animal. Judged.
- [ ] D8. From Save A, kill a person (a bandit). The first box says **a
      person**.
- [ ] D9. If convenient, other kinds: skeleton or draugr (**one of the
      undead**), a spider or troll (**a creature**). Write the wording seen
      and which General Stats line rose:
- [ ] D10. From Save A2, kill an animal. Judged in the same way, although
      the counters were not zero when the oath was sworn.

## E. Forsaking from the power

- [ ] E1. From Save A: power → **Forsake the oath**. A box confirms it.
- [ ] E2. The power shows the "no oath" message again.
- [ ] E3. Kill an animal. Nothing from the mod. Wait ten seconds.
- [ ] E4. Power → **Swear the oath**. The confirmation mentions earlier
      kills. The power shows Animals Killed 1 as the record at swearing.
- [ ] E5. Kill another animal. Judged.

## F. Duplicates

- [ ] F1. From Save A, kill two enemies as close together as you can (two
      wolves from one pack). Exactly one naming box, one choice box and one death. Write the
      wording (it may say "2 animals" or "an animal"):
- [ ] F2. From Save A, kill a rabbit. Exactly one judgement, even though the game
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

## H. Kill recorded just before a save

Hard to hit; record it as not reproduced if you cannot.

- [ ] H1. From Save A, quicksave at the instant a killing blow lands, so the
      save is written before the first box appears. Load that quicksave.
      You are judged on load: naming box, then the choice.
- [ ] H2. Accept. The character dies and the game reloads. If it reloads
      that same quicksave, the choice is asked again each time; it never
      kills without asking.
- [ ] H3. Choose **Forsake the oath**. The character lives and the loop
      ends.

## I. Judgement accepted while the player cannot die (PC console)

`setessential 7 1` flags the player's actor base as Essential;
`setessential 7 0` clears it. Neither changes a stat. Run this on a
throwaway copy and do not keep the saves. These items describe the build
after the review changes of 2026-12-27; the results recorded below for
I1–I5 were obtained with the earlier build and need repeating.

- [ ] I1. Load Save A. Open the console, enter `setessential 7 1`, close it.
- [ ] I2. Kill an animal, and accept the judgement. The character does not
      die. A box says the Divines cannot claim you now and that you will
      be asked again. Note anything odd (kneeling, staggering).
- [ ] I3. Console: `setessential 7 0`. Within a couple of seconds the choice
      is asked again by itself. The character is **not** killed without
      that question. Accept: the character dies.
- [ ] I4. Repeat I1–I2. Use the power: the choice box appears again.
      **Forsake the oath**. Then `setessential 7 0`: the character lives
      and no further box appears.
- [ ] I5. Repeat I1–I2, then make a manual save and load it. The choice box
      appears on load. Forsake: the character lives, also after
      `setessential 7 0`.
- [ ] I6. Rapid reload. Repeat I1–I2 and make a manual save (**Save P**).
      Console `setessential 7 0`, and before answering anything load
      Save P again at once, several times in a row, without quitting the
      game. Each load asks the choice; the character never dies without an
      Accept given after that load. Also load Save P right after a fresh
      game start.
- [ ] I7. Repeat I1–I2, then sit in the inventory or pause menu for ten
      seconds, and switch to another window and back. Nothing happens on
      returning: no box and no death while the flag is set.
- [ ] I8. Optional: repeat I1–I3 with `tgm` (god mode) instead of
      `setessential`. The script cannot see god mode. Expected: accepting
      calls the kill once; if the character lives, a box two seconds later
      says the Divines could not claim you. Record what happens, and
      whether the character dies later after `tgm` is turned off.
- [ ] I9. One loop only. With Papyrus logging on, from Save A use the power
      several times, reload Save A twice, then get judged and accept under
      `setessential 7 1`. Checks should continue about once per interval,
      not faster. Record anything in the log that suggests doubled ticks.

## J. Scripted scenes

Not run. These are the cases the script cannot make safe by itself; see
"Known limit" in the controller document.

- [ ] J1. If a save is at hand: get judged and accept during a scripted
      scene or conversation. Record whether the boxes appear, whether the
      character dies, and whether the game recovers normally.
- [ ] J2. Pending forsake in a scene. Get judged and accept during a scene
      in which the player cannot die (a kill-move or a scene that defers
      kills). If the character lives, use the power and **Forsake the
      oath**. Let the scene end. Record whether the character then dies
      anyway. If it does, that is the known limit, confirmed.

## K. Nothing was altered

- [ ] K1. At no point did a General Stats counter go down or reset, other
      than by loading an earlier save.
- [ ] K2. Every save is still present and loads. The mod created none.
- [ ] K3. The mod never closed the game or sent it to the main menu. The
      only reloads were Skyrim's own after a death.

## Results so far (2026-12-26)

Maintainer's PC, Steam, Skyrim Special Edition 1.7.104.0.8, with
`PacifistMode.esp` enabled; the Alduin experiment files were moved out of
`Data` first. The Survival Mode Creation is present (its hunger popup
appeared); the full list of installed Creations has not been recorded
yet. The plugin itself was built against `Skyrim.esm` and `Update.esm`
only. Disposable level 1 character near Riverwood, on
a save that predates the plugin. Reported by the maintainer with photos.
The run is still in progress; anything not listed has not been run.

| Item | Result |
| --- | --- |
| Compile, all three scripts | Passed, no source changes |
| A1 six counters at zero | Passed |
| A2 power present (existing save, first load) | Passed |
| A3–A4 "no oath" menu, **Not now** | Passed |
| A5 nothing in the journal, before and after swearing | Passed |
| B1–B2 swear with zero kills; pure-oath text; "oath holds" menu | Passed |
| D1–D2 own kill (wolf): naming box "an animal", then choice box showing Animals 1 | Passed. The first box appeared during the kill camera, within about a second |
| D3 **Accept**: character dies | Passed, immediately |
| D4–D5 game reloads Save A; counters back to 0; oath holding | Passed |
| D6 **Forsake** at judgement: lives, "no oath" menu, later kills ignored | Passed (two further kills, ten seconds, nothing) |
| D7 / B4 swear again with 3 kills: "blood on your hands", 3 kills; menu shows 3 at swearing | Passed |
| D10 kill under that oath: choice box shows only the 1 kill since swearing; accept, die, reload Save A | Passed |
| G1, G3 after a death reload, oath holds and a new kill is judged | Passed |

One crash to desktop occurred after these tests, while the game sat for
about ten hours on a Survival Mode hunger popup. Cause not investigated;
no mod box was on screen and nothing was in progress.

Second session (2026-12-27), same setup, after a full restart of the game:

| Item | Result |
| --- | --- |
| G5 load Save A after quitting to desktop: oath holds; own kill is judged | Passed |
| C1–C2 wolf killed by Riverwood villagers, player dealt no damage: counters stay 0, no box, oath holds | Passed |
| E1–E3 forsake from the power; "no oath" menu; later kill ignored | Passed |
| G4 load Save 0: "no oath", six zeros | Passed |
| I1–I2 player base flagged Essential, kill, accept: character does not die | Passed |
| I4 (first half) power re-asks the choice while the death is pending | Passed |
| I3 clear the flag: the choice was asked again (console time read as a possible load); accept, character dies, game reloads | Passed, by the re-ask path |
| I5 save while a death is pending, load: choice box appears by itself; forsake; lives, also after clearing the flag; "no oath" menu shows the kill | Passed |
| F3 power used repeatedly: one box at a time, oath holds | Passed |
| F2 rabbit: one judgement | Passed (Bunnies Slaughtered value not recorded) |
| F1 two kills close together: one naming box, one choice box, one death | Passed (wording seen not recorded) |

After these tests the in-game wording was changed (see the controller
document's text pass), the controller was recompiled and the records
edited. A spot check from Save 0 (Magic menu entry, swearing, one kill)
was reported correct. The full checklist was not repeated with the new
wording.

Found on 2026-12-27: after accepting and dying, switching to another
window before the game reloaded and then back showed the choice box
again. Either answer did nothing and the reload went ahead. Cause: the
real-time gap check read the pause as a possible load. Harmless, but
confusing. The script now does not ask while the player is dead. The
maintainer recompiled and reported it working correctly the same day.

Third session (2026-12-29), controller `be5bb1c`, a new game:

| Item | Result |
| --- | --- |
| The power is present on a new character | Passed. The menu cannot be opened while the character is bound; the power is listed once their hands are cut free |
| Six counters at zero; swearing gives the clean-hands text and adds mercy | Passed. Log: "oath sworn", all six at 0 |
| The rest of the escape from Helgen | Not run, by choice |

### Which source revision each result belongs to

| Results | Controller source at commit | Notes |
| --- | --- | --- |
| Both tables above | `e928639` | First compile. Wording "Pacifist Mode", "oath of peace", "the gods". |
| Wording spot check | `3537a47` | Text only, and the judgement box no longer takes counters. |
| Kill-and-accept recheck | `50e94b9` | Backup Health damage removed. |
| Window-switch retest | `11c232a` | No question while the player is dead. |
| Maintainer's report "it worked" | `ffc807c` | Review changes: behaviour behind I1–I5 and all scheduling. Compiled without changes. Asked to repeat D1–D3, D6 and I1–I3; the report did not itemise which were run. |

The commit for the first two rows is taken from the order of work, not
from a recorded hash on the PC; the checklist's "Commit of the scripts
compiled" line was not filled in at the time.

### Unverified

- With the review changes (`ffc807c`): only the unitemised report above.
  G1–G3, F3, I4–I5 and anything else not named there have not been
  repeated on that build.
- Never run on any build: C3 (trap, fall, follower, summon), D8–D9
  (person, undead, creature wording), E4–E5, F4, H (kill recorded just
  before a save), I6–I9 as now written, J (scripted scenes), K (explicit
  check that nothing was altered), a new game (A2 was an existing save).
- Xbox: not built, not tested.

## Results

    Passed:
    Failed (item, what happened, screenshot):
    Not run / not reproduced:
    Measured delay before the judgement box (D1):
    Notes for Xbox follow-up:

A failed item is useful. Record what you saw rather than retrying until it
passes. None of this covers Xbox, the Alduin finale, or the optional rules.
