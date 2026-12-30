# Oathkeeper's Mercy

> Since 2026-12-30 the oath around this power works as described in
> [OATHS.md](OATHS.md): sworn only at zero, and breaking it means death. The
> mercy logic was not changed, but the script it lives in was, so the results
> below belong to earlier commits. `CheckCounters`, `WaitForMercy` and
> `SyncMercyPower` are now `CheckDeeds`, `WaitUntilSettled` and `SyncPowers`.
> Mercy is the life oath's only boon (decided 2026-12-29). Several names have
> changed since: see the table at the top of [CONTROLLER.md](CONTROLLER.md).

The power that lets an oath holder release a beaten enemy the game will
not let anyone else kill. It is the answer to the Protected-enemies
milestone; the decisions that led to it are P10 to P16 in
[PROTECTED.md](PROTECTED.md).

## Status

- **Controller `2acc0eb` was compiled and tested on the maintainer's PC**
  (2026-12-28). It worked on a quest-protected wolf and on Alduin. See
  "Results" for what was run, on which commit, and what was not.
- **The controller changed after review**, first in `abae90f`, last in
  `3474742`: it is stricter about which count it takes back. `abae90f`
  passed M2 to M4, and `3474742` passed M5 (Alduin) and the M6 cases
  listed under "Results". It changed once more in `be5bb1c`, because a
  vampire or a dremora raises **two** counters for one kill and `3474742`
  would have taken back neither. `be5bb1c` has passed the vampire runs,
  the wolf (M3) again and Alduin (M5) again.
- What it rests on was first measured on the PC with throwaway test builds
  (branch `experiment/bleedout-finish`), on a wolf protected only by a
  quest alias:
  - `79991ad`, `22f3cf4`: script damage, a deferred kill, `Kill` naming a
    bystander and `Kill` naming the actor itself did not kill it.
    `Kill(player)` did, and Animals Killed rose by one.
  - `2eaa825`: after `Kill(player)`, `Game.IncrementStat("Animals
    Killed", -1)` put the counter back, and the game's General Stats
    page showed all six kill counters at 0.
- In-game ways to kill without credit do not help here. The maintainer
  reports (2026-12-28, from their own earlier play in the unmodded game,
  not a test of this project) that a dismissed follower, the bleed from
  the Targe of the Blooded, and falls all kill ordinary enemies without
  raising the player's counters, and that **none of the three kills a
  protected enemy**. They remain good ways to deal with ordinary enemies
  under the oath, which judges only the counters.
- Not measured: the same on a person (Hendraheim's warrior is one), and
  on an enemy protected by its base record in the game's data.

## How it behaves

- **Who has it.** The player holds the lesser power **Oathkeeper's
  Mercy** only while the oath holds. It is given on swearing, taken away
  when a kill is judged or the oath is forsaken, and put right on every
  load.
- **Casting.** A free, aimed bolt. The bolt and the glow it leaves on
  whoever it strikes are existing game effects chosen in the Creation
  Kit. The effect is not hostile: striking a friend does nothing and is
  no crime.
- **When it acts.** Only on an actor that is hostile to the player, is
  not a follower, is down (in bleedout, or at zero health or below), and
  that no readable flag makes unkillable (Essential, ghost,
  invulnerable). Such an enemy is being kept alive by a protection; an
  unprotected one would already be dead.
- **What it does.** A script kill in the player's name. The game's
  ordinary death follows; the body stays where it fell, so loot and
  quest markers are untouched, and a quest waiting for that death sees
  what it expects. The kill adds one to a kill counter, and the
  controller takes that one back at once.
- **What the player sees.** The bolt, the glow, the enemy falling, and a
  corner note. A different corner note says when the power struck
  someone it cannot act on. Both notes are Message records, so they can
  be translated.
- **The oath is not broken by it.** While the kill is made and
  corrected, the controller's counter check stands aside. The count is
  taken back only if the target is dead, the game names the player as its
  killer, and only from the counters that a kill of the target's own kind
  raises, by one each. That is one counter for most enemies and two for a
  vampire (People, Undead) or a dremora (People, Daedra). A player who
  makes a kill of their own in the same moment has that count left over
  and is judged.
- **A save in the middle.** The load itself corrects nothing. The script
  that was making the kill is expected to be stored in the save and to
  carry on from the same line; one save made between the kill and the
  correction did so (M6, `3474742`). If it does not, the kill is given up
  after about ten seconds, nothing is taken back, and a raised counter is
  judged. That fallback is not tested.

Limits:

- An Essential enemy cannot be killed at all and is left alone, as in
  the unmodded game.
- The game still regards the player as the killer in every way other
  than the counter. For a hostile enemy that is not expected to matter;
  it is not measured.
- Vanilla Papyrus does not say which death raised a counter. If the game
  counted **nothing** for the mercy kill, and the player's own kill of the
  same kind landed within about a second, that count would be taken back
  wrongly. This is theoretical: every mercy kill measured so far was
  counted. If the game counted the mercy **later** than that, the count
  would stay and the player would be judged. Both are accepted: decision
  P17 in [PROTECTED.md](PROTECTED.md).
- A target with none of the ActorType keywords the mod reads has the one
  counter that went up taken back, so there the same limit covers a real
  kill of any kind. One protected enemy like this is known; see P17.
- Only the six kill counters are corrected. If such a kill moves any
  other statistic, that is not undone.

## What changed in the scripts

- `PacifistModeMercyEffectScript` (new): attached to the power's magic
  effect; passes the struck actor to the controller.
- `PacifistModeControllerScript`: three new optional properties (the
  power and two messages); `GrantMercy`, `CanReceiveMercy`,
  `KindsOf`, `IsCounted`, `AbandonMercy`, `WaitForMercy`, `SyncMercyPower`;
  `CheckCounters` stands aside while a mercy kill is in flight and repeats
  a reading that one overlapped; the oath menu waits for one to finish;
  the power is synced on init, load, swearing, forsaking and judgement.
  `GrantMercy` is the only place the mod changes a stat, by one for each
  counter its own kill raised.
- If the three new properties are left empty the oath behaves exactly as
  before.

## Creation Kit setup

Do this in `PacifistMode.esp`, with the two scripts compiled first
(`PacifistModeControllerScript`, then `PacifistModeMercyEffectScript`).

### 1. Two messages

Object Window → **Miscellaneous → Message** → right-click → **New**,
twice. Leave **Message Box** unchecked on both, so they show as corner
notes. No title, no buttons, **Owner Quest** empty.

| ID | Text |
| --- | --- |
| `PacifistModeMercyGrantedMsg` | `You grant them mercy.` |
| `PacifistModeMercyRefusedMsg` | `Your mercy has no effect here.` |

### 2. Magic effect

Object Window → **Magic → Magic Effect** → **New**.

- ID `PacifistModeMercyEffect`, Name `Oathkeeper's Mercy`.
- Effect Archetype: **Script**. Casting Type: **Fire and Forget**.
  Delivery: **Aimed**.
- Flags: check **No Duration**, **No Magnitude**, **No Area**. Leave
  **Hostile** and **Detrimental** unchecked.
- Projectile: `TurnUndeadProjectile`.
- Hit Shader: `HealFXS`. (Alternatives to try: `HealMysticFXS`,
  `TurnUnFXShader`.)
- Casting Art: `TurnUndeadHandEffects`. Casting Light:
  `MagicLightTurnUndeadHand01`. These give the swirl and light in the
  hands.
- Magic Item Description:
  `Release a beaten foe whom your oath forbids you to strike down.`
- Scripts → **Add** → `PacifistModeMercyEffectScript` → **Properties** →
  set `Controller` to `PacifistModeQuest`.

### 3. Lesser power

Object Window → **Magic → Spell** → **New**.

- ID `PacifistModeMercyPower`, Name `Oathkeeper's Mercy`.
- Type: **Lesser Power**. Casting: **Fire and Forget**. Delivery:
  **Aimed**.
- Effects → right-click → **New** → `PacifistModeMercyEffect`, magnitude
  0, duration 0.
- Leave auto-calculate off and cost at 0.

### 4. Fill the controller's new properties

Open `PacifistModeQuest` → **Scripts** → `PacifistModeControllerScript`
→ **Properties** → **Auto-Fill All**, then check:

| Property | Value |
| --- | --- |
| `PacifistModeMercyPower` | `PacifistModeMercyPower` |
| `PacifistModeMercyGrantedMsg` | same-named message |
| `PacifistModeMercyRefusedMsg` | same-named message |

Save the plugin and close the Creation Kit.

## Test checklist

Record the commit each result belongs to. Never save over a zero-kill
save; make new saves.

### M1. Power comes and goes with the oath

- [ ] On the zero-kill save with no oath: the Magic menu's Powers list
      has no Oathkeeper's Mercy.
- [ ] Swear the oath: Oathkeeper's Mercy appears.
- [ ] Forsake the oath from the oath power: it is gone.
- [ ] Swear, save, load: it is still there.

### M2. It refuses what it should

Oath sworn.

- [ ] Cast at a villager: nothing happens to them, no bounty, corner
      note "Your mercy has no effect here."
- [ ] Cast at a hostile wolf that is still standing: same note, the wolf
      is unharmed.

### M3. Quest-protected enemy (the wolf rig)

`PacifistAliasTest.esp` enabled with its protect-only build. Oath sworn
on the zero-kill save.

- [ ] A wolf attacking the player is noted as quest-protected. Do not
      hit it. Let villagers down it. It kneels and does not die.
- [ ] Cast Oathkeeper's Mercy at it: glow, the wolf dies, corner note
      "You grant them mercy."
- [ ] No judgement box appears in the next ten seconds.
- [ ] General Stats: all six kill counters still 0. Screenshot.
- [ ] The oath power still says the oath holds.

### M4. A real kill is still judged

- [ ] Oath sworn, kill an animal yourself: judgement as before, and
      Oathkeeper's Mercy is gone afterwards.

### M5. Alduin

Only after M1 to M4 pass. From the Sovngarde save, oath sworn, without
the wolf rig's help.

- [ ] Alduin reaches bleedout and stalls. Cast Oathkeeper's Mercy at
      him: he dies and the ending plays.
- [ ] No judgement; kill counters unchanged from before the fight.
      Screenshots before and after.

### M6. Only its own count is taken back

Added after review. Disposable saves only; run before M5. The
same-moment kills use the test script on `experiment/bleedout-finish`,
which makes the second kill itself. The other cases have no test yet.

- [ ] A mercy that fails while the player makes a real kill: judged.
- [ ] A mercy that works while the player kills the same kind of
      creature: judged.
- [ ] The same with a different kind: judged.
- [ ] A save written before the target dies, after it dies but before the
      correction, and after the correction, each loaded: no counter ends
      up lower than the player's own kills. Repeat one with a real kill
      in the same moment: judged.
- [ ] The counters are read by the loop while a mercy kill runs: not
      judged. A real kill afterwards: judged.

## Results

### 2026-12-28, commit `2b77d67` (wolf rig `da9be6c`)

Compiled by the maintainer in the Creation Kit with no source changes;
records made as in "Creation Kit setup", with the refusal note's text
changed by the maintainer to `Your mercy has no effect here.` The saved
plugin was read back and matches.

- **M1: pass** (maintainer's report; ScreenShot17 shows the power and
  its description after swearing). The power appears on swearing, goes
  on forsaking and returns on swearing again. The reload line of M1 was
  not run.
- **M2: pass for a villager** (maintainer's report): bolt, glow on the
  target, the refusal note, villager unharmed and not hostile, no
  bounty. The standing hostile wolf line of M2 was not run.
- **M3: pass.** Zero-kill save, oath sworn. Script log: wolf 635099
  quest-protected at 14:31:32, down at 14:32:52, `mercy ... dead TRUE,
  count taken back TRUE` at 14:32:56, and no kill-detected line after
  it. General Stats afterwards (ScreenShot19): all six kill counters 0.
  The maintainer's words: "looking good"; which of the checklist lines
  they watched (the note, no judgement box, the oath still holding) is
  to be confirmed.
- M4 and M5 were run later, on `2acc0eb`; see below.

Observed, not part of the checklist:

- After any use of the oath power it is greyed out in the Magic menu
  and does not respond for about five seconds (the maintainer pressed
  the key repeatedly and counted). It happens after "Keep the oath"
  too, so it is not caused by the mercy power; it looks like a recovery
  time on the shared shout and power slot. Cause not confirmed.
- The power showed no swirl in the hand while aiming. Later the same day
  Casting Art was added to the effect and it does (see "Decided" below).
- The trace line's "before" counters show the value after the
  correction's bookkeeping (Animals 1), because the log line reads the
  same array the correction updates. The statistics themselves are
  right. Fixed in `2acc0eb`; the Alduin line below prints correctly.

### 2026-12-28, controller `2acc0eb`

Compiled by the maintainer with no source changes; the effect script is
unchanged since `2b77d67`. The plugin is the one committed with these
results, with the casting art added.

- **M1, reload line: pass.** Saves with the oath sworn were loaded and the
  power was there. The Sovngarde save was made before the power existed
  and received it on load (ScreenShot20, ScreenShot21).
- **M4: pass** (maintainer's report: judged, forsook, power gone). Script
  log: `kill detected, slain an animal`, Animals 1, at 14:51:18; oath
  forsaken after judgement at 14:51:22. The mod did not take the
  player's own kill back.
- **M5, Alduin: pass.** The wolf rig was switched off. The heroes downed him and
  the maintainer cast the power. Script log at 15:06:25: `mercy ... dead
  TRUE, count taken back TRUE, before People 1, Animals 6, Creatures 2,
  Undead 27, Daedra 0, Automatons 0`, and no kill-detected line. General
  Stats before (ScreenShot22) and after (ScreenShot23) are identical, and
  the oath still holds (ScreenShot24). Maintainer's report: no damage
  dealt to Alduin, the note "You grant them mercy." appeared,
  Dragonslayer completed, and Tsun returned the player to Skyrim. After
  the return the six counters are still the same (ScreenShot25), the
  oath still holds, and the log has no judgement.
- Not run: M2's line for a hostile enemy that is still standing.

### 2026-12-28, controller `abae90f` (wolf rig `da9be6c`)

Compiled by the maintainer with no source changes. Same plugin. The script
source is unchanged from `abae90f` to `3fe268b`.

- **M2, standing hostile wolf: pass** (maintainer's report): the refusal
  note was shown. The rig logged the wolf at health 22 throughout, until
  others downed it.
- **M3: pass.** Script log at 15:29:03: `dead TRUE, killer [Actor <
  (00000014)>], rise 1, count taken back TRUE`, all six counters 0 before.
  ScreenShot26, 26 seconds later: all six at 0, and no judgement logged.
  The oath power still said the oath holds (maintainer's report).
- **M4, after a mercy in the same game: pass.** `kill detected, slain an
  animal`, Animals 1, at 15:32:07; forsaken at 15:32:10. ScreenShot28:
  Animals 1, the rest 0. The mercy power was gone (maintainer's report).

### 2026-12-28, M6 same-moment kills, controller `abae90f` (rig `1d97a9e`)

The rig kills a harmless creature in the player's name the instant the
mercy kills the protected wolf. Oath sworn, all six counters 0 before.

- **Same kind (a hare): pass.** At 15:44:15 Animals reached 2 while the
  correction was running. The mod saw a rise of one and took one back,
  leaving 1. Judged at 15:44:16 for "an animal" (ScreenShot29);
  Animals 1 afterwards (ScreenShot31).
- **Different kind (a skeleton): pass, by refusing.** At 15:48:18 both
  counts were already there (`rise -2, count taken back False`). Nothing
  was taken back, and the player was judged for "an animal, one of the
  undead" (ScreenShot32). **The mercy's own count stayed on the record**
  (Animals 1, Undead 1, ScreenShot33). The maintainer called this a bug,
  and it breaks the rule in P13. The controller now takes back the count
  of the target's own kind; the repeat on it is below.
- The maintainer found "an animal, one of the undead" wrong to read. The
  judgement text now joins the last item with "and". Compiled; no run
  has shown that text yet.
- Which of the two happens depends on timing, not on the kind.
- Not run: a mercy that fails, the save cases, and the counter loop
  overlapping a mercy on purpose.

### 2026-12-28, M6 same-moment kills again, controller `3e3eaf5` (rig `1d97a9e`)

Compiled by the maintainer with no source changes. Both runs start from
Save18: oath sworn, six counters 0, wolves at the village.

- **Hare: pass.** 15:59:16, Animals 2 straight after both kills, one taken
  back. Judged for "an animal" (ScreenShot34); Animals 1, the rest 0
  (ScreenShot35).
- **Skeleton: pass.** 16:00:51, Animals 1 and Undead 1 straight after both
  kills; the Animals count was taken back. Judged for "one of the undead"
  only (ScreenShot36); Undead 1, the rest 0 (ScreenShot37).
- **Not shown by these runs:** whether the script had both kills in view
  when it chose, which is the case that failed on `abae90f`, or only the
  wolf's. The log line did not say; `3474742` adds it.

### 2026-12-28, M6 mid-save and same-moment, controller `3474742` (rig `f00a36d`)

Both scripts compiled by the maintainer with no source changes.

- **Save between the kill and the correction: pass.** The rig asked for a
  save the instant the wolf died; the game made a new one, Save19, at
  16:08:26. The log has the save before the controller's `mercy on` line,
  and that line appears again after Save19 is loaded (16:09:13), so the
  saved script carried on and took the count back once. Afterwards: all
  six counters 0 (ScreenShot38), the oath holds, and no judgement at any
  point (maintainer's report and the log).
- **Skeleton with both kills in view: pass.** 16:11:06: `kind 1, rise 1,
  count taken back TRUE ... seen People 0, Animals 1, Creatures 0, Undead
  1`. This is the case that failed on `abae90f`. Judged for "one of the
  undead" only (ScreenShot39); Undead 1, the rest 0 (ScreenShot40).
- Not run: a mercy that fails; a save before the target dies or after the
  correction; a real kill together with a mid-mercy save; a given-up kill.

### 2026-12-28, which counters a kill raises (no oath, no script involved)

From Save16, the maintainer killed two spawned enemies by hand:

- A vampire (`00107a9f`): **People 1 and Undead 1** (ScreenShot48).
- Then a dremora (`00023a95`): **People 2 and Daedra 1**, Undead still 1
  (ScreenShot49). One kill, two counters each time.

### 2026-12-28, M5 Alduin again, controller `3474742`

Wolf rig switched off. From Save14 (oath sworn), with a new Save20 made
after clearing the mist.

- **M5: pass.** Before: People 1, Animals 6, Creatures 2, Undead 27, Daedra
  0, Automatons 0, oath holds (ScreenShot41, ScreenShot42). Script log at
  16:22:21: `kind 2, rise 2, count taken back TRUE`, with Creatures seen
  at 3. The note "You grant them mercy." is in ScreenShot43. Straight
  after, and again back in Skyrim, all six counters are as before and the
  oath holds (ScreenShot44 to ScreenShot47). No judgement in the log.

### 2026-12-28, a vampire, controller `be5bb1c` (rig `f00a36d`)

Compiled by the maintainer with no source changes. A spawned level 1
vampire (`00107a9f`), protected by the rig and downed by villagers. God
mode on. Oath sworn, six counters 0 before.

- **Ordinary mercy: pass.** 16:45:52: `seen People 1 ... Undead 1; taken
  back People 1 ... Undead 1`. All six at 0 (ScreenShot50, ScreenShot51)
  and the oath holds. **Murders, Assaults and bounty did not change**: the
  rig compares them too, and reported only People and Undead, then
  nothing. This is the first target that counts as a person.
- **Save in the middle of it: pass.** Save22 was made before the
  correction. After loading it (16:47:28) both counts were taken back once,
  the oath holds, and there was no judgement (maintainer's report and the
  log).
- **A skeleton killed in the same moment: pass.** 16:48:34: `seen People 1
  ... Undead 2; taken back People 1 ... Undead 1`. Judged for "one of the
  undead" (ScreenShot52); Undead 1, the rest 0 (ScreenShot53).
- Not run: a dremora as the target; an ordinary living person.

### 2026-12-28, M3 the wolf again, controller `be5bb1c` (rig `f00a36d`)

From Save18 (oath sworn, six counters 0).

- **M3: pass.** Script log at 16:51:19: Animals seen at 1 and taken back
  1. The maintainer reports the test passed, with no further detail; the
  log shows no judgement.

### 2026-12-29, M5 Alduin again, controller `be5bb1c`

Wolf rig switched off. From Save20, stopped after the mercy; the return
to Skyrim was not repeated.

- **M5: pass.** Before: People 1, Animals 6, Creatures 2, Undead 27, Daedra
  0, Automatons 0 (ScreenShot54). Script log at 13:16:58: he is dead,
  Creatures seen at 3 and taken back 1. The note "You grant them mercy."
  is in ScreenShot55. Eleven seconds later all six counters are as before
  (ScreenShot56). No judgement in the log.
- The oath power says the oath still holds (maintainer's report).
- The maintainer saw Alduin's health bar this time without having swung at
  him, and thinks a fireball that hurt them nearby may be why. The cause
  was not looked into; the result was the same.

### Decided after these runs (2026-12-28)

- First the maintainer chose to make Oathkeeper's Mercy a two-handed
  Restoration spell, to get a swirl while aiming. **Superseded the same
  day:** the maintainer asked whether the swirl could simply be added to
  the power, tried it, and it works. **It stays a lesser power**, with
  Casting Art `TurnUndeadHandEffects` and Casting Light
  `MagicLightTurnUndeadHand01` added to its effect (now in "Creation
  Kit setup"). No school, no both-hands requirement.
- The maintainer's report of the power with the art, on controller
  `2acc0eb`: it shows the glow and effect in the hands; it can be held
  in both hands and charged; on release only one hand fires, because of
  the recovery wait, so a double cast does not happen.
- The maintainer confirmed for M3 on `2b77d67`: the note "You grant
  them mercy." appeared, no judgement box came in ten seconds, and the
  oath power still said the oath holds.
