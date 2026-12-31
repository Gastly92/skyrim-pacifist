# The oaths

How the mod's oaths work now, what was decided about them, and how to test
them. This is the current document. [CONTROLLER.md](CONTROLLER.md) describes
the first version of the life oath and is kept as the record of it;
[MERCY.md](MERCY.md) is still current for Oathkeeper's Mercy.

## Status

| Item | State |
| --- | --- |
| Life and crime oaths | On `main`. Compiled and mostly tested by the maintainer on `eea19e8`; see the checklist. |
| Oath to Relish No Victory, and Bunnies Slaughtered in the life oath | Compiled by the maintainer and tested in the game on `59f704c`, 2026-12-31: section V of the checklist. After review the take-back of both marks was rewritten. On `d885328` the maintainer compiled both scripts, and V12 to V14 passed. Mercy on an actual rabbit has not been tried. |
| Oath to Bend No Will | Built 2026-12-31, **not tested**. Its script was compiled in a scratch folder only, not installed. See section S of the checklist. |
| [`Data/PacifistMode.esp`](../Data/PacifistMode.esp) | The records for the last two rows were added **by a script, not in the Creation Kit**. Those for Bend No Will have not been loaded in the Creation Kit or the game yet. The version on `59f704c` loaded in the Creation Kit with no warning naming the mod. The texts changed after that; the version on `aeadb15` runs in the game. |
| Xbox | Not built, not tested. |

## The maintainer's rules for every oath

1. Choose a category of the journal's counters and keep it at 0. The oath gives
   that a story and the boon rewards it.
2. **An oath can be sworn only while all of its counters read 0.** (Decided
   2026-12-29. It replaces the decision of 2026-12-26 that kills already on
   record were allowed. "If you start this on a character that already played
   through the campaigns, you lose out on the challenge.")
3. **Breaking an oath means death.** The player gets a box that says what they
   did, with one button. There is no longer a choice to forsake it there.
4. An unbroken oath can be forsaken from its power, and sworn again while the
   record stays clean.
5. **No counters in any box.** Words only: showing numbers breaks immersion.
6. Oaths are separate. Each has its own power, and one can be held or broken
   without the other.
7. **No quest lists and no handling of named quests.** A rule must be general.
   Miraak, Harkon and his court are the only agreed exceptions, for later.
8. Where the game leaves an oath keeper no clean way through, the mod provides
   one. Mercy does that for protected enemies; the crime oath does it for
   trespass and false accusation.
9. The mod is self-contained: it does not depend on other mods.
10. Vanilla Papyrus only. Never alter or delete a save.
11. **An oath never makes the game easier.** It gives only the tools it needs to
    work, so some oaths have no boon. (Maintainer, 2026-12-31: "we only provide
    the tools that make these oaths work".)
12. **No quest that reaches the player unasked may get stuck because of an oath**,
    miscellaneous ones included: by entering a place, by a courier, by someone
    walking up, or by a rumour overheard. A quest that needs the player to start a
    conversation is their own choice. A failed quest is fine; only active ones
    matter. (Maintainer, 2026-12-31.)

## What each oath watches

| Oath | Breaks it | Boon |
| --- | --- | --- |
| **Take No Life** | People, Animals, Creatures, Undead, Daedra and Automatons Killed; Souls Trapped; Wings Plucked; Bunnies Slaughtered | Oathkeeper's Mercy |
| **Commit No Crime** | Murders, Assaults, Horses Stolen, Pockets Picked, Items Pickpocketed, Items Stolen, Locks Picked | Trespass and false accusation are taken off the record |
| **Relish No Victory** | Brawls Won, Critical Strikes, Sneak Attacks, Backstabs, Weapons Disarmed | Oathkeeper's Peace |
| **Bend No Will** | Persuasions, Bribes, Intimidations | None needed |

A rabbit raises Animals Killed as well as Bunnies Slaughtered (maintainer). Both
are watched, just in case one can rise alone. Trampling one on horseback was the
suspected way, but it does not kill them (maintainer, 2026-12-31). When one act raises several counters, the box names
the first in the oath's own order.

### The crime oath's reasoning

- Every real crime has a counter of its own, and each of those breaks the oath.
  So **while the oath holds, no crime has been committed, and any bounty or jail
  mark must be false.**
- These are therefore taken back to 0: Trespasses, Total Lifetime Bounty,
  Largest Bounty, Times Jailed, Days Jailed, Fines Paid, Jail Escapes. A corner
  note appears when it happens.
- They are taken back only if still there one check (about a second) later, with
  the crimes read again and clean, in case a crime's bounty is counted before
  the crime.
- **Hold bounties are not touched.** They are what the player owes now, and the
  game lowers them itself. The player pays a small one; the mod clears the
  record it leaves.
- Swearing needs the whole Crime page at 0, with nothing owed to any hold.
- **Hitting a peaceful animal is an assault.** The game raises Assaults for it: one
  arrow in a wild deer, still alive (screenshot 105), and killing a rabbit, wild or
  made with the console (104). A wild rabbit raises Assaults, Animals Killed and
  Bunnies Slaughtered. Fighting and killing wild wolves does not break the oath. Decided 2026-12-31: this breaks the oath, and the box shown
  before swearing says so. The mod cannot tell who was assaulted, and the counter
  should stay at 0 anyway.
- Two bounties have no counter: a failed pickpocket attempt, and being seen
  turning into a werewolf or Vampire Lord. Neither breaks the oath (decided:
  only the counters matter).

### The combat oath's reasoning

In the scripts and the plugin its name is "Combat"; the name players see is Oath
to Relish No Victory (maintainer, 2026-12-30).

- **It is about how you fight, not whether.** The maintainer's playthroughs bring
  foes down with the targe and shout them off heights, like "a crazed hermit
  pacifist". That is chaos. What the oath forbids is controlled or menacing.
- Ordinary blows do not break it: the game keeps no count of them. Poisons Used is
  left out. Weapons Disarmed stays in although Unrelenting Force can raise it,
  because timing the shout is part of the challenge.
- Favorite Weapon is ignored. It is a name, which a script can neither read nor
  set. It fills in when a weapon connects, for most weapons with a living creature
  (maintainer); Nettlebane on the Eldergleam's roots does it too.
- **Oathkeeper's Peace** works only in an agreed brawl. The game runs those
  through one quest, `DGIntimidateQuest`, which knows the opponent and makes them
  Essential meanwhile. The power takes away all their health by script, so they
  kneel and cannot die, and the game carries on as if they had been beaten. If
  they are not Essential, nothing happens.
- It is cast on the player: any magic of the player's on the opponent counts as
  cheating and ends the brawl.
- Using it always shows the calm spell's glow and sound on the player, even
  when nothing comes of it (maintainer's request, 2026-12-30). An opponent who
  yields glows too. The glow is only a look, not magic on them.
- The game then counts a brawl won, once the player has talked to the opponent.
  **That one mark is taken back** (decided 2026-12-30), even if the oath has ended
  by then. A second mark, or a brawl won by hand, is judged. The power refuses an
  opponent who is already down. It does accept one who has been hit but not
  beaten.
- The mark is forgiven only in the brawl where that opponent was seen to yield. If
  that brawl ends without a mark, or another one begins, nothing is forgiven any
  more. The mod stops waiting before it lowers the counter, so it can never lower
  it twice.
- **Known limit, accepted by the maintainer on 2026-12-31.** The mod looks about
  once a second, and the game does not say which brawl a mark came from. Suppose
  the opponent yields and that brawl ends without a mark, and then another is won
  by hand and ends too, all while the game's scripts are stalled. The mod would
  take back the second brawl's mark, and it would not be judged. The counter
  still ends at 0, which is what matters most here. Being stricter after a stall
  could kill a player who kept the oath.

## How it behaves

- **One quest per oath**, each with a script that extends
  `PacifistModeOathScript`. A new oath is a list of counters, its texts, a power
  and whatever its boon needs.
- **Watching:** the counters are read about once a second while an oath holds.
- **Judgement:** the box is shown, then the player is killed. The game reloads a
  save by itself, as after any death.
- **No death loop.** Loading a save in which the oath was already broken never
  kills. A quiet box says the oath lies broken, and the player lives on without
  it. This covers a save made between the deed and the death.
- **If the player cannot be killed** (a readable protection flag, or something
  the script cannot see), the oath is broken and over all the same, and a box
  says so. The kill is not tried again later. This replaces the old waiting and
  asking again.
- **Known limits.** A kill the engine holds back may still land later, as
  before. A quicksave made in the tenth of a second between pressing the button
  and dying might kill once more when loaded. When one act breaks both oaths,
  each judges on its own and the first death ends it, so the second box may
  never show. A loaded save is kept from killing by a half-second wait that lets
  the load be noticed first. That is a margin, not a guarantee; B4 to B6 test
  both. Forsaking the crime oath waits for a take-back in progress, but for no
  more than about fifteen seconds. If one were stuck for good, the oath would
  still end, and a trespass, bounty or jail mark could stay on the record. No
  record is expected to go below 0 that way: a take-back stops when the oath ends, and an
  old one is given up if the oath is sworn again. This has not been provoked or
  tested.
- **A leftover box is harmless.** Loading another save from the console while a
  judgement box is open leaves the box on screen. Pressing its button there did
  nothing: the player lived and the oath held (maintainer, `eea19e8`,
  screenshot 98).
- **All player-facing text is in the plugin**, as Message records, so it can be
  translated. This settles P16 in [PROTECTED.md](PROTECTED.md).

## What the design rests on

Maintainer's PC, unmodded behaviour or console, 2026-12-29 and 2026-12-30. The
mod was installed at `be5bb1c`, no oath sworn.

| Finding | Evidence |
| --- | --- |
| Total Lifetime Bounty, Largest Bounty and Times Jailed can be lowered to 0 while a 3,000 bounty is owed, and stay there | Console `ModPCMiscStat`, screenshots 64 and 65. The mod uses `Game.IncrementStat`; for that see C2 and C5 |
| The Reach bounty clears by itself at the end of the mine; the lowered counters did not return or go below 0; Days Jailed, Fines Paid and Jail Escapes stayed 0 | Screenshot 66 |
| Cidhna Mine can be finished without a credited kill: say "Madanach says hello" to Grisvar, and another prisoner killed him. People Killed, Assaults and Murders were 0 afterwards | Maintainer's report, one run |
| Duach gives the skooma on a successful Persuade without raising Persuasions. Skooma to Borkul raises no Bribes | Screenshot 62; maintainer's report |
| The Tower Stone leaves Locks Picked alone, so it is the way through locks | Maintainer's report |
| Brawling does not raise Assaults | Maintainer's report |
| One trespass in Calcelmo's museum, caught by a guard and the 5 gold fine paid, raised only Trespasses (1), Total Lifetime Bounty, Largest Bounty and Fines Paid (5 each) on the Crime tab | Screenshots 67 to 69 |
| Those four can then be lowered to 0 | Console `ModPCMiscStat`; maintainer's report |

The mod's own script lowers Trespasses, Total Lifetime Bounty, Largest Bounty and
Fines Paid too: C1 and C2 below. Times Jailed as well: C5. Days Jailed and Jail
Escapes have not come up yet.

## Installing the test build

1. Quit Skyrim and the Creation Kit.
2. Copy the nine `.psc` files from `papyrus/` into `Data\Source\Scripts`, and
   `Data/PacifistMode.esp` over the one in `Data`. Keep a copy of the old ones.
3. Creation Kit → **File → Data** → tick the masters, select `PacifistMode.esp`,
   **Set as Active File**. Load it. Note any warning that names `PacifistMode`.
4. **Gameplay → Papyrus Script Manager** → filter `PacifistMode`. Compile
   `PacifistModeOathScript` first, then the four other oath scripts, then the rest.
5. Open `PacifistModeLifeQuest`, `PacifistModeCrimeQuest`, `PacifistModeCombatQuest`
   and `PacifistModeSpeechQuest` → **Scripts** → **Properties**. Every property should
   be filled except `PollInterval`. `DeedMsgs` has 9, 7, 5 and 3 entries.
6. Close the Creation Kit without saving, unless something had to be fixed.
7. **Use a new character.** Saves made with an earlier build of the mod are not
   supported: they keep the old list of judgements, without the rabbit.

## Test checklist

Write down the commit. Tick only what you saw yourself. **Clean** means the
character has every counter of that oath at 0.

Results so far are the maintainer's, 2026-12-30, on `5f83070`, compiled on their
PC, with a new character made by `coc Riverwood` from the main menu. After that
the life oath's records and script were renamed, and the crime oath's
take-back was guarded against running twice: `eea19e8`, also compiled on their PC.
O1, O3 to O5, L1 to L5, C1 to C6, C8, C9, C11 and
B1 to B5 passed on `eea19e8`. Later commits on this branch changed only documents.

Characters made that way all share one character ID, and the game's Load list did
not show their new saves although the files were written. Use the console
instead: `save oathtest`, `load oathtest`.

### V. Oath to Relish No Victory, and the rabbit

Results are the maintainer's, 2026-12-31, on `59f704c`, compiled on their PC, with
a new character. Later commits changed only texts in the plugin. The other sections
were passed on `eea19e8`. Repeated on this build:

- L1: V9 below.
- L5: mercy on a spawned wolf that the test rig protected and villagers downed. It
  died, Animals Killed was taken back, nothing was judged (report and log).
- C1: only by raising Trespasses with `ModPCMiscStat`. The corner note came and it
  went back to 0. The crime oath's script has not changed since `eea19e8`.

A quick brawl: `setstage TG01 20`, then `coc RiftenBeeAndBarb` and talk to
Keerava about her debt. Uthgerd did not offer one when tried.

- [x] V1. A new character has a third power, *Oath to Relish No Victory*. Swearing
      it adds *Oathkeeper's Peace*. *All three oaths sworn together.*
- [x] V2. **Most important.** Under the oath, agree to a brawl and use the power
      without a blow. You glow, the opponent kneels, glows and lives. Talk to
      them. Brawls Won is back at 0 within a few seconds and the oath holds.
      Assaults 0. *Keerava. Knelt, both at 0. The log shows "yielded TRUE", then
      "taken back Brawls Won 1 of 1" ten seconds later.*
- [x] V3. After using the power in one brawl, win another by hand: judged, "won a
      brawl". *Peace on Keerava, then Bersi by hand. Judged, and died.*
- [x] V4. The power outside a brawl: the glow on you, "There is no one here to
      yield", and nothing else. People nearby do not react. *Screenshot 101. The
      sound was not mentioned.*
- [x] V5. Beat the opponent by hand and use the power once they are down: refused,
      then judged. *Keerava. Screenshots 102 and 103, and the log: broken by
      Brawls Won, struck down.*
- [ ] V6. A sneak attack, a backstab, a critical strike and a disarming: each
      judged. Note which counters each one raised. *So far each counter was raised
      with `ModPCMiscStat`: all four boxes named the right deed. One bow
      sneak attack on a bandit raised Sneak Attacks and Critical Strikes by 1 each
      and left Backstabs at 0 (screenshots 106 and 107); the crime oath, held alone,
      did not react. A real backstab and a real disarming are still open.*
- [x] V7. Save after the opponent kneels but before talking to them. Load, talk:
      the mark is still taken back. *Bersi, saved while kneeling, Skyrim closed and
      started again. Everything 0, no box; the log shows the mark taken back.*
- [x] V8. Use the power, then forsake the oath before talking to the opponent. The
      mark is still taken back. *Keerava. Brawls Won 0, no box, and the oath could
      be sworn again.*
- [x] V9. Kill a rabbit under the life oath: judged once, as Animals Killed. *Read in
      the log. With the crime oath also held, that is broken too, by Assaults;
      its box came first, and the player died once.*
- [x] V10. Trample a rabbit on horseback. *Not possible: the maintainer could not
      kill one that way, and thinks they remembered it wrong.*
- [x] V11. Trade a few punches first, then use the power before the opponent is
      down: they yield, and the mark is taken back. *Keerava, from 125 to 101
      health by hand. Everything 0; the log agrees.*

After the review of `d4cb9ca`, on the rewritten take-back. The maintainer compiled
the two changed scripts and ran these on `d885328`, 2026-12-31:

- [x] V12. Use the power, then leave without talking to the opponent, so that the
      brawl ends without a mark. Win another brawl by hand: judged. *Peace on
      Keerava, left by `coc`, then Bersi by hand. Screenshot 108. The log shows "no
      mark to take back, the brawl ended without a mark", then broken by Brawls
      Won, struck down.*
- [x] V13. Repeat V2, V7 and V8. *All with Keerava. Brawls Won 0 each time, no box
      in V2 and V7, and the oath could be sworn again after V8. The log shows
      "taken back Brawls Won 1 of 1" once in each.*
- [x] V14. Repeat mercy on a wolf (L5): its script changed too. *With the test rig,
      on `d885328`. It died, no box, Animals Killed 0; the log shows that one mark
      raised and taken back.*

Not tested by hand, because the moment is too short to hit: a take-back that is
interrupted, and a rabbit counted for another reason during a mercy on something
else.

### S. Oath to Bend No Will

Nothing here has been run.

- [ ] S0. A character with a clean speech record has a fourth power, *Oath to Bend No
      Will*. Swear it, forsake it, swear it again. With Persuasions, Bribes or
      Intimidations above 0 it is refused in words.
- [ ] S1. Persuade, bribe and intimidate, each with success: each judged, and the
      box names the right deed.
- [ ] S2. Fail a persuasion and an intimidation: the counters stay 0 and the oath
      holds.
- [ ] S3. Bribe a guard over a bounty: judged as a bribe.
- [ ] S4. Take a "(Brawl)" choice: Intimidations stays 0.
- [ ] S5. Cicero: offer him help, then turn on Astrid. "Delayed Burial" fails, no
      jester entry is left, Persuasions 0.
- [ ] S6. The Forsworn Conspiracy: reach Thonar's journal without speaking
      Rhiada round. With the crime oath's counters in view, take Weylin's note
      and Thonar's journal and record whether Items Stolen rises.
- [ ] S7. The House of Horrors: let Tyranus walk up, then answer "Sorry. I don't know
      anything." Nothing from the quest is in the journal. Do the same and walk off
      without answering.

### O. Both oaths

- [x] O1. A new character has two powers: *Oath to Take No Life* and *Oath to
      Commit No Crime*. Nothing from the mod is in the journal.
- [x] O2. Each offers its own oath, with no numbers in the box. **Not now**
      closes it. *Screenshots 71 and 72.*
- [x] O3. Swear both. Mercy appears with the life oath. *Maintainer's report.*
- [x] O4. Forsake one: the other still holds. Swear it again: allowed. *Crime
      oath forsaken: Mercy stayed. Life oath forsaken: Mercy went, and came back
      on swearing again. Maintainer's report and the log.*
- [x] O5. Save, load: both still hold, and no box appears. *Named save.*

### L. Life oath

- [x] L1. Kill an animal under the oath: one box naming an animal, one button,
      then death. The game reloads. *A chicken in
      Riverwood. Screenshot 94 and the log. It also raised Assaults, so the crime
      oath broke a second later: a village's animals count as its people.*
- [x] L2. Pluck a butterfly's wings under the oath: judged, "plucked the wings".
      *Screenshot 95 and the log.*
- [x] L3. Trap a soul in something another actor kills: judged, "trapped a soul".
      *A wolf killed by villagers. Screenshot 97; the log names Souls Trapped, not
      Animals Killed, so the kill was not counted as the player's.*
- [x] L4. Without the oath, kill an animal, then use the power: refused in words.
      *Maintainer's report.*
- [x] L5. Mercy still works on a downed protected enemy, and the oath holds.
      *See C9.*

### C. Crime oath

- [x] C1. **First, and most important.** Under the oath, enter a private room
      until Trespasses rises. Within a few seconds it reads 0 again, the corner
      note appears, and the oath holds. *Calcelmo's museum. Screenshot 73; the
      log says "taken back Trespasses 1".*
- [x] C2. Stay until a bounty comes, then pay the guard. Afterwards the whole
      Crime page reads 0 and the oath holds. *5 gold paid. Screenshots 74 and
      75, the log, and the maintainer's report of a clean Crime page. The corner
      note showed three times: trespass, bounty, fine. Repeated on `eea19e8`:
      screenshots 76 to 80 and the log.*
- [x] C3. Steal something unseen: judged, "taken what was not yours", then death.
      *Bread in the Riverwood inn. Screenshots 81 and 82; the log names Items
      Stolen. After loading the save from before it, the log shows no judgement.*
- [x] C4. The same for a picked lock, a picked pocket and hitting a townsperson.
      *Townsperson: screenshot 93 and the log. Lock and pocket: maintainer's
      report and the log (Locks Picked, Pockets Picked).*
- [x] C5. Swear, then `setstage MS02 0`. In the mine the jail and bounty records
      go back to 0 and the oath holds. The Reach bounty stays until the end of
      the quest. *Times Jailed 1 and both bounty records of 3,000 taken back;
      still 0 more than two minutes later. Screenshots 85 to 89 and the log. The
      quest was not finished on this build.*
- [x] C6. Win a fist fight someone agreed to: the oath holds. *Assaults 0, Brawls
      Won 1 (maintainer's report); no judgement in the log. After `coc` straight
      into an inn, Uthgerd did not offer her bet.*
- [ ] C7. Spar with Vilkas when joining the Companions. Record whether Assaults
      rises.
- [x] C8. With a bounty owed and no oath, use the power: refused in words.
      *Screenshot 91.*
- [x] C9. Holding **both** oaths, use mercy on a downed protected **person**.
      Record Murders, Assaults and any bounty. *A spawned vampire (`00107a9f`),
      which counts as a person, protected by the test rig and downed by
      villagers. People and Undead rose by 1 and were taken back. Twelve seconds
      later the six kill counters, Murders, Assaults and Total Lifetime Bounty
      were all as before, and nothing was judged (log). The rig picks only an
      enemy that is attacking the player, so spawn it outside the village. An
      ordinary living person is still untested.*
- [ ] C10. Trespass, save as soon as the corner note appears or just before,
      and load that save a few times. Every record ends at 0, none below 0.
- [x] C11. Trespass and forsake the oath at once. Trespasses reads 0 afterwards.
      *Maintainer's report. In the log the ordinary check took it back three
      seconds before the oath was forsaken, so forsaking **during** a take-back
      was not hit.*

### B. A broken oath and saves

- [x] B1. Quicksave the moment a killing blow lands, before the box. Load that
      save: a quiet "lies broken" box, and the character lives. If it is too
      quick to hit, write "not reproduced". *Done with a theft: open the console
      the instant the item is taken and `save oathbroken`. The save was made
      before the mod had seen the theft; loading it, the log says "broken, Items
      Stolen, on load TRUE", with the quiet box (screenshot 96) and no death.*
- [x] B2. From that save the power says the oath lies broken and does not offer
      it. *Maintainer's report.*
- [x] B3. `setessential 7 1`, then break an oath: after the button, a box says
      the Divines cannot claim you but the oath is broken. `setessential 7 0`:
      nothing more happens. *Maintainer's report. The log has the oath broken by
      Assaults and no death.*
- [x] B4. Holding **both** oaths, kill a townsperson: at least one box, one
      death. Record whether the second box showed. *A Markarth guard, one hit. One
      box, the life oath's. The log has the crime oath broken by Murders a second
      after the death, so its box never showed. Screenshots 83 and 84.*
- [x] B5. Load the save from before B4 several times without repeating the deed:
      both oaths hold and nothing kills. *The same named save was used for C3 and
      B4; the log shows no judgement after any load of it.*
- [ ] B6. Save while a judgement is being carried out, if it can be hit, and
      load it several times: never a death, only the quiet box.

## Later oaths

Ideas and decisions. **Do not build from this without asking.**

**The rule for every later oath (maintainer, 2026-12-30): the mod must not force
the player to avoid a questline.** The life and crime oaths let nearly every
quest be finished; the known exceptions are planned work.

**Five oaths in all** (maintainer, 2026-12-30): the three built ones and two more.
They echo the Dark Brotherhood's Five Tenets, which forbid theft and murder only
among themselves. The mod's text does not mention the Brotherhood.

- **Oath to Bend No Will**: built, see the next section.
- **Oath to Invite No Curse** (name agreed; its theme is purity): Diseases Contracted, Days as
  a Vampire, Necks Bitten, Vampirism Cures and Mauls break it. Vampirism is a
  choice, or carelessness; Dawnguard can be finished without it.
- The Companions' ritual forces the werewolf form, and nothing else found gives
  it. Direction agreed in principle, subject to the tests: the **first** Werewolf
  Transformation is taken back once and remembered in the save, for good; any
  later one breaks the oath. Days as a Werewolf is taken back, because the cure
  comes only at the end of that story and a limit would be a trap.
- To test before building: the ritual raises Werewolf Transformations by exactly
  one; a script can lower both werewolf counters; which diseases count. If the
  first two fail, do not watch those two counters at all.
- Known risk: Hircine's cursed ring can change a werewolf at random.
- Not known: whether becoming a werewolf or catching vampirism raises Diseases
  Contracted. The maintainer thinks both do. To be tested.
- Joining the Companions swaps the reminder to speak with their leader for "Talk
  to the Companions leaders for work", which returns even after their last quest
  (read in `CompanionsHousekeepingScript`). Lines that give the first reminder:
  Adrianne "What can you tell me about Whiterun?", Jon Battle-Born "Any place I
  can find work?", Eorlund "Who are the Companions?", Njada and Torvar "Who's in
  charge around here?".
- Vampire Transformations is not tracked. Dawnguard's script raises it, but
  `ModPCMiscStat "Vampire Transformations" 1` showed nothing in the journal
  (maintainer, 2026-12-30). Days as a Vampire should catch a Vampire Lord.
- By quest, in Skyrim.esm: 64 have a marked speech check and 15 a marked brawl; 11
  have both. A brawl is mostly the other face of an intimidation, often the
  same line. So Oathkeeper's Peace helps in few of the 64.
- Which quests need a speech check, the DLCs included, is in
  [QUEST-AUDIT.md](QUEST-AUDIT.md#speech-checks).

Notes on brawls, kept from the combat oath's design:

- Losing a brawl only ends it. A Companions job requires winning one, which is
  why the maintainer has never finished that line.
- Vilkas's trial is a separate quest whose scripts never touch Brawls Won. It
  passes after three hits, or when he kneels. It is still the C7 check for
  Assaults.

## Design: the Oath to Bend No Will

Agreed with the maintainer, 2026-12-31, and built the same day. The texts are
proposals until the maintainer has seen them in the game.

| Part | Design |
| --- | --- |
| Breaks it | Persuasions, Bribes, Intimidations |
| Boon | None. Nothing was found that the oath needs help with |
| Exceptions | None. No counter is taken back, and no quest is treated specially |
| Name in scripts and plugin | "Speech": `PacifistModeSpeechOathScript`, `PacifistModeSpeechQuest` |
| Power description (proposed) | Vow never to persuade, bribe or intimidate anyone. |
| Deeds named in the box (proposed) | persuaded someone; bribed someone; intimidated someone |

Everything else is the shared base: sworn only with all three counters at 0, read
about once a second, judged by death, forsaken from its power.

Read in the game's scripts, not played:

- **Only a success counts.** `FavorDialogueScript` raises the three counters, and
  the dialogue calls it on the lines where the check succeeds. A failed attempt
  should leave the oath whole.
- **A brawl is not an intimidation.** `Intimidate()` does not count while the brawl
  quest runs. Many favours offer a brawl when the player is not intimidating
  enough.
- **A few lines count without a label**, for example "Falk asked me to check it
  out." for the Pelagius Wing. See [QUEST-AUDIT.md](QUEST-AUDIT.md#speech-checks).
  The box shown before swearing warns of it.

The tests are in section S of the checklist.

## Considered and turned down

Recorded so they are not proposed again.

| Idea | Why not |
| --- | --- |
| An oath of simple living (Hours Slept, Hours Waiting, Food Eaten, Books Read, Skill Books Read, Training Sessions, Horses Owned) | Dropped 2026-12-30: the maintainer means to play on Survival Mode, which needs sleep and food |
| Taking marks back because they were "done to you", judged case by case; or the player declaring "I kept my oath" | The maintainer disliked both. The rule above needs neither: no crime was counted, so the mark is false |
| A power or automatic step that clears quests or reminders from the journal | Needs a list of quests: a script cannot ask which quests are active, or which is selected |
| Making stolen quest items the player's own, paying for them, or putting them in the inventory | Special handling, or simply not right |
| Stopping people from approaching the player | Hacky, and could break quests |
| Better prices as the boon of Bend No Will | An oath must not make the game easier (2026-12-31) |
| A power that forgives one persuasion, or forgiving the one in Cicero's errand | Not needed: turning on Astrid ends that errand without a persuasion |
| Blocking werewolf or vampire form under the crime oath | Not a crime counter, and would block the Companions |

Undecided: a power to move everything the player carries, quest items included,
into a chest.

Known and accepted: Eltrys gives his note and a journal reminder to anyone who
lingers in Markarth's market after the attack there, and theft quests must be
declined.
