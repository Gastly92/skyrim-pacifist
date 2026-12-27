# Protected enemies: direction for the next milestone

Status: **direction agreed with the maintainer on 2026-12-27. Nothing here
is built, compiled or tested.** This replaces "the Alduin patch" as the
next milestone.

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
| Finish on bleedout: script-kill a Protected enemy that a non-team attacker has downed | Fallback only, for protection a script cannot clear. Allowed only if testing shows the scripted kill raises no counter. |
| A mercy power the player uses on a downed enemy | Dropped. The player acts, and it is the most likely to credit a kill. |
| An oath exception for killing Protected enemies | Rejected. It raises the counters. |

## Proposed implementation (not agreed in detail, not yet safe)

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

- Does `SetProtected(false)` from the controller take effect on an actor
  whose protection a quest script switched on (Alduin)?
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
