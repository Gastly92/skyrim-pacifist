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

Reported by the maintainer, not tested in this project: **a follower's
kill counts in the player's kill counters.** (Checklist item C3 in
[CONTROLLER-TEST.md](CONTROLLER-TEST.md) was never run.) So followers are
never a way past a Protected enemy: with protection removed, a follower's
kill is credited to the player and the oath judges it like any other.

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
| Remove the protection while the oath holds | **Chosen direction.** The mod kills nothing, so it cannot raise a counter itself. |
| Finish on bleedout: script-kill a Protected enemy that a non-team attacker has downed | Fallback only, for protection a script cannot clear. Allowed only if testing shows the scripted kill raises no counter. |
| A mercy power the player uses on a downed enemy | Dropped. The player acts, and it is the most likely to credit a kill. |
| An oath exception for killing Protected enemies | Rejected. It raises the counters. |

## Proposed implementation (not agreed in detail)

A sketch for the next session to confirm with the maintainer before
building. It was chosen because it needs no new records in the plugin:
only the controller script changes.

- In the controller's existing polling loop, while the state is Active,
  sample a few nearby actors each tick with the vanilla
  `Game.FindRandomActorFromRef(player, radius)`.
- For each one that is not the player, not dead, hostile to the player
  (`IsHostileToActor`) and whose actor base reports `IsProtected()`, call
  `SetProtected(false)` on that base. Polling also covers a quest that
  sets the flag again later, as `MQ305` does at stage 120.
- Never touch Essential, and never touch actors that are not hostile to
  the player, so followers and quest-givers keep their protection.
- Open: whether to remember which bases were changed and restore the flag
  when the oath is forsaken. "Only while the oath holds" suggests yes.
- Open: whether to tell the player when it happens (a notification), and
  with what wording.

If random sampling misses actors in practice, the known alternatives are
an invisible cloak ability on the player that attaches a script to nearby
actors, or a second quest whose aliases find nearby actors. Both need new
records in the plugin.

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

## First PC test, once something is built

1. Use the Skuldafn portal save from the first session, with the
   **vanilla, unedited** `MQ305` script. The experiment's edited files
   stay out of `Data`.
2. Swear the oath. Record the six kill counters.
3. Enter Sovngarde and start the Alduin fight. Use Dragonrend but do not
   attack him.
4. Pass: the heroes kill Alduin without a bleedout stall, all six counters
   are unchanged, the outro plays, and Tsun returns the player with the
   oath still holding.
5. Repeat on one ordinary Protected enemy outside the main quest, with a
   guard or other non-team attacker doing the damage.

## Known limits, whatever is built

- A quest that requires the **player** to be the killer cannot be
  completed under the oath. That is a real limit of a no-kill run.
- Enemies kept **Essential** by a quest until a scripted moment are not
  covered.
