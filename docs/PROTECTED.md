# Protected enemies: direction for the next milestone

Status: **direction agreed with the maintainer on 2026-12-27. The feature
is not built.** A throwaway experiment was run on the PC the same day; see
[PC experiment](#pc-experiment-2026-12-27). It changes the proposed
implementation: the rule now proposed is to clear Protected **at the
moment an enemy is in bleedout**, not for as long as the oath holds. That
rule is not yet agreed; the open decisions are listed below. This
replaces "the Alduin patch" as the next milestone.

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

## Open decisions for the maintainer

- [ ] **P1. Adopt "clear Protected at bleedout" as the rule?** While the
  oath holds: when a hostile, non-Essential, non-teammate actor is in
  bleedout, clear Protected on its base; set it back when that actor is
  dead or no longer in bleedout, and whenever the oath stops holding.
  Options: (a) this rule; (b) the earlier sketch, clearing Protected for
  as long as the enemy is hostile, limited to Unique bases.
  Recommendation: (a). It worked on Alduin, needs no Unique check, makes
  no kill call, and has the flag off for seconds instead of the whole
  fight. Blocks: writing the real feature.
- [ ] **P2. Shared bases under P1.** The change is still made on a base.
  With the flag off only while one hostile actor is down, is that
  acceptable for a base that other actors share, or must shared bases
  still be skipped? Test 1a as written forbids any change to a shared
  base. Recommendation: decide after measuring how long the flag is
  really off. Blocks: test 1a's pass condition.
- [ ] **P3. How enemies are found.** (a) Random sampling in the script,
  no new records, may miss an enemy for a few seconds in a crowd; (b) a
  small finder quest with aliases in the plugin, several enemies at once,
  needs new records. Recommendation: (b) for the real feature. Blocks:
  the build.
- [ ] **P4. Tell the player?** Whether anything is shown when protection
  is lifted, and the wording. Recommendation: nothing in normal play.
- [ ] **P5. Followers.** Lifting protection lets a follower finish an
  enemy they could previously only down. If that kill is credited to the
  player (reported, never measured here), the player is judged. Accept
  for now and measure in test 3? Recommendation: yes.
- [ ] **P6. More oaths (O2 in the [plan](PLAN.md)).** Is this rule tied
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

Made by the maintainer in the authoring session on 2026-12-27.

1. **One general rule, not a patch per quest.**
2. **Nothing the mod does may raise an in-game kill counter.** Any
   approach that does is not an option.
3. **It applies only while the oath holds.**
4. **Direction: while the oath holds, Protected is removed** from enemies,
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

| Option | Outcome |
| --- | --- |
| Remove the protection while the oath holds | **Chosen direction.** The mod calls no kill itself; that no counter rises must still be measured. |
| Finish on bleedout: script-kill a Protected enemy that a non-team attacker has downed | Fallback only, for protection a script cannot clear. Allowed only if testing shows the scripted kill raises no counter. **Measured 2026-12-27: a plain `Kill()` did not kill Alduin in bleedout**, so it does not work as written. |
| Clear Protected only while the enemy is in bleedout | **Now proposed (decision P1).** Worked on Alduin with no kill call and no counter change. |
| A mercy power the player uses on a downed enemy | Dropped. The player acts, and it is the most likely to credit a kill. |
| An oath exception for killing Protected enemies | Rejected. It raises the counters. |

## Earlier implementation sketch (superseded in part by decision P1)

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

## Unknowns to settle on the PC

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

## PC tests, once something is built

Run the isolated tests 1a and 1b first. Do not start with Alduin.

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

## Known limits, whatever is built

- A quest that requires the **player** to be the killer cannot be
  completed under the oath. That is a real limit of a no-kill run.
- Enemies kept **Essential** by a quest until a scripted moment are not
  covered.
