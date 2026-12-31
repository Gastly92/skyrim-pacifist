# The oaths

How the mod's oaths work now, what was decided about them, and how to test
them. This is the current document. [CONTROLLER.md](CONTROLLER.md) describes
the first version of the life oath and is kept as the record of it;
[MERCY.md](MERCY.md) is still current for Oathkeeper's Mercy.

## Status

| Item | State |
| --- | --- |
| Scripts in [`papyrus/`](../papyrus) | Written 2026-12-30. Claude ran the game's own compiler on them into a scratch folder: 6 of 6, no errors or warnings. **Not yet compiled or run by the maintainer.** |
| [`Data/PacifistMode.esp`](../Data/PacifistMode.esp) | The new records were written into the file **by a script, not in the Creation Kit**, starting from the maintainer's last build. It was read back and every link resolves. **Not yet opened in the Creation Kit or the game.** |
| In the game | Nothing here has been run. The results under "What the design rests on" are from the unmodded game and the console. |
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

## What each oath watches

| Oath | Breaks it | Boon |
| --- | --- | --- |
| **Take No Life** | People, Animals, Creatures, Undead, Daedra and Automatons Killed; Souls Trapped; Wings Plucked | Oathkeeper's Mercy |
| **Commit No Crime** | Murders, Assaults, Horses Stolen, Pockets Picked, Items Pickpocketed, Items Stolen, Locks Picked | Trespass and false accusation are taken off the record |

A rabbit raises Animals Killed as well as Bunnies Slaughtered (maintainer), so
Bunnies Slaughtered is not watched separately. (Decided
2026-12-30: it will be, as the ninth counter. The maintainer thinks trampling a
rabbit on horseback may raise it alone. Not built or tested.) When one act raises several
counters, the box names the first in the order above.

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
- Two bounties have no counter: a failed pickpocket attempt, and being seen
  turning into a werewolf or Vampire Lord. Neither breaks the oath (decided:
  only the counters matter).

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
2. Copy the six `.psc` files from `papyrus/` into `Data\Source\Scripts`, and
   `Data/PacifistMode.esp` over the one in `Data`. Keep a copy of the old ones.
3. Creation Kit → **File → Data** → tick the masters, select `PacifistMode.esp`,
   **Set as Active File**. Load it. Note any warning that names `PacifistMode`.
4. **Gameplay → Papyrus Script Manager** → filter `PacifistMode`. Compile
   `PacifistModeOathScript` first, then the other five.
5. Open `PacifistModeLifeQuest` and `PacifistModeCrimeQuest` → **Scripts** →
   **Properties**. Every property should be filled except `PollInterval`.
   `DeedMsgs` has 8 entries on the first and 7 on the second.
6. Close the Creation Kit without saving, unless something had to be fixed.
7. **Use a new character.** Saves made with an earlier build of the mod are not
   supported.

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

The maintainer's own list of counters they keep at 0 (2026-12-29), sorted into
possible oaths. **Ideas, not agreed designs. Do not build from this.**

| Oath | Counters | Known problems |
| --- | --- | --- |
| Plain speech | Persuasions, Bribes, Intimidations | Some quests offer only these or a brawl |
| Clean body | Diseases Contracted, Days as a Vampire, Days as a Werewolf, Necks Bitten, Vampirism Cures, Werewolf Transformations, Mauls | The Companions' story makes the player transform |
| No combat | Brawls Won, Critical Strikes, Sneak Attacks, Backstabs, Weapons Disarmed | See below |

Order: no combat is next (maintainer, 2026-12-30), then plain speech and clean
body.

**The rule for every later oath (maintainer, 2026-12-30): the mod must not force
the player to avoid a questline.** The life and crime oaths let nearly every
quest be finished; the known exceptions are planned work.

**Five oaths in all** (maintainer, 2026-12-30): the two built ones and three more.
They echo the Dark Brotherhood's Five Tenets, which forbid theft and murder only
among themselves. The mod's text does not mention the Brotherhood.

- **Oath to Bend No Will** (name agreed): Persuasions, Bribes and Intimidations
  break it. On its own, because a speech check is nearly always a shortcut
  rather than the only way.
- **Fighting** (no name yet): the five of no combat, with the yield power. The
  name must stay true for someone holding all five oaths who still fights with
  the targe and the shout, and start with another letter than B, C, I or T.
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
- In Skyrim.esm, 78 of 87 different persuade lines can raise Persuasions, 44 of
  54 intimidate lines Intimidations, and 34 of 41 bribe lines Bribes. The
  skooma line in Cidhna Mine does not. The DLCs were not counted.
- By quest, in Skyrim.esm: 64 have a marked speech check and 15 a marked brawl; 11
  have both. A brawl is mostly the other face of an intimidation, often the
  same line. So the yield power helps in few of the 64.
- Thieves Guild (dialogue read, not played): where the main quests need someone's
  help (`TG01`, `TG04`, `TG06`, `TG07`), at least one marked choice raises no speech
  counter in its own script. The checks in `TG00`, `TG02` and `TG03` look optional.
- Still to check for a way through without raising a counter: `MS05` (Olaf's
  verse), `MG04` (finding the Augur), `MQ301`, and the DLCs.

Notes for **no combat** (in design, nothing built):

- Decided: its boon is a power that makes an opponent yield without a blow.
- Decided: winning a brawl that way still raises Brawls Won, so the mod may take
  back that one mark, as mercy does with its own kill. Never a brawl won with
  fists, and never one from before the oath. AGENTS.md gets this exception in
  the change that builds it.
- Decided: the power works only in an agreed brawl.
- Decided: it breaks on five counters only: Brawls Won, Critical Strikes, Sneak
  Attacks, Backstabs and Weapons Disarmed. Ordinary blows do not break it.
- Decided: Weapons Disarmed stays in although Unrelenting Force can raise it.
  Timing the shout is part of the challenge.
- Planned, no objection so far: Poisons Used is left out.
- The maintainer does fight in these playthroughs: foes are brought down with
  the targe, and shouted off heights. The name must not promise otherwise.
  Proposed, not agreed: "Oath to Seek No Glory", with "Oathkeeper's Peace" for
  the boon. They do not recall a bash ever counting as a critical strike.
- Favorite Weapon is on the same journal page. It is a name, so a script cannot
  read it. From the maintainer's play: it fills in when a weapon connects, not
  when it is drawn or swung. For most weapons that takes a living creature;
  Nettlebane on the Eldergleam's roots also does it. Staffs: not known.
- Decided: the oath ignores Favorite Weapon. No way to set it back to "None" is
  known, and the maintainer may accept seeing Nettlebane there.
- Read in the game's scripts, not tried. Brawls run through one quest,
  `DGIntimidateQuest`, which knows the opponent, so no list of people is needed.
  The opponent's kneeling (bleedout) moves it to the win. Brawls Won rises in a
  later step, so the mod must wait for the mark instead of judging it.
- Any magic effect the player puts on the opponent counts as cheating and ends
  the brawl. The power must act through a script, not as a spell on them.
- Losing a brawl only ends it. A Companions job requires winning one, which is
  why the maintainer has never finished that line.
- Test it with a brawl. Vilkas's trial is a separate quest whose scripts never
  touch Brawls Won; the maintainer remembers the same. It passes after three
  hits, or when he kneels. It is still the C7 check for Assaults.
- Nettlebane must be used on the roots around the Eldergleam. The maintainer has
  found no way past them without it.

## Considered and turned down

Recorded so they are not proposed again.

| Idea | Why not |
| --- | --- |
| An oath of simple living (Hours Slept, Hours Waiting, Food Eaten, Books Read, Skill Books Read, Training Sessions, Horses Owned) | Dropped 2026-12-30: the maintainer means to play on Survival Mode, which needs sleep and food |
| Taking marks back because they were "done to you", judged case by case; or the player declaring "I kept my oath" | The maintainer disliked both. The rule above needs neither: no crime was counted, so the mark is false |
| A power or automatic step that clears quests or reminders from the journal | Needs a list of quests: a script cannot ask which quests are active, or which is selected |
| Making stolen quest items the player's own, paying for them, or putting them in the inventory | Special handling, or simply not right |
| Stopping people from approaching the player | Hacky, and could break quests |
| Blocking werewolf or vampire form under the crime oath | Not a crime counter, and would block the Companions |

Undecided: a power to move everything the player carries, quest items included,
into a chest.

Known and accepted: Eltrys gives his note and a journal reminder to anyone who
lingers in Markarth's market after the attack there, and theft quests must be
declined.
