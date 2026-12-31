# Quest audit: endings that break a no-kill run

Documentation only. Nothing here is built. Agreed: Q1, under "Decisions",
and the limits on it. It answers the
maintainer's question of 2026-12-28: how to handle Harkon and Miraak, and
which other quests in the Anniversary Edition have the same problem.

**Every finding below was read from the game's files. None has been tested
in the game**, except where a line says so.

## What was read

- The 80 official plugin files on the maintainer's PC: `Skyrim.esm`,
  `Update.esm`, the three expansions, and the 75 Creations listed in
  `Skyrim.ccc`. The protected-enemy lists come from the survey in
  [PROTECTED.md](PROTECTED.md).
- Every compiled script in the game's and the Creations' archives: 15,169
  scripts, all readable. The search looked for a kill made in a named
  actor's name, a spell cast by the player from a script, deaths held back
  by a script ("deferred kill"), and death scripts that ask whether the
  player was the killer.

It cannot find everything. See "What this audit can miss".

## The four kinds of problem

| Kind | What happens | Does Oathkeeper's Mercy help? |
| --- | --- | --- |
| **A. Forced credit** | The game's own script kills the enemy in the player's name | No |
| **B. Only the player can finish them** | The enemy is Protected | Yes, if hostile, down and not Essential |
| **C. The quest asks who the killer was** | An ally's kill does not count for the quest | No: these are not Protected, so they die instead of going down |
| **D. Killing is the point** | The quest is a murder or a sacrifice | Not meant to |

Oathkeeper's Mercy is the power in pull request #11.

## A. Forced credit

| Quest | What the script does | Avoidable? |
| --- | --- | --- |
| **Dragonborn finale**, Miraak (`DLC2MQ06`) | At 10% health, after three dragon deaths, his death scene starts whoever hurt him. The script then has the player cast `DLC2KillMiraakSpell` on him: 9,001 Health damage. The maintainer reports the player is credited | No |
| **Dawnguard finale**, Harkon's court (`DLC1VQ08` stage 60) | On the Dawnguard side only, `Kill(player)` on 12 named vampires and 2 death hounds, to clear any still alive as the fight starts | Only if others have killed all 14 first |
| **Dawnguard finale**, Harkon himself | Held alive at 0 health, then released. **No killer is named**, so who is credited is not known; it may be whoever hit last. The maintainer recalls the player being credited | Unknown: measure first |
| **Old Friends** (Dragonborn), Ildari (`DLC2TT2`) | Essential until the player pulls out her heart stone, which runs `KillEssential(player)`. Her death sets stage 500 | No. Mercy refuses her because she is Essential |
| **Dwarven puzzle dungeon** (Creation `ccTWBSSE001`), spider boss | Breaking the generators hurts the boss; at 0 health the script runs `Kill(player)`, whoever broke them | Perhaps, if allies can kill the boss directly. Not known |
| **Moss Mother Cavern**, Valdr (`dunMossMotherQST` stage 50) | If the spriggans are cleared and he was never healed, `Kill(player)` | Yes: heal him first |
| **Lost Valley Redoubt**, the Briarheart (stage 90) | If the hagravens' scene ends without the ritual completing, `Kill(player)` | Probably: let the ritual finish |

Miraak's script also holds a dragon's death and finishes it with script
damage that names nobody. That should not be credited; not tested.

## B. Protected enemies whose death moves the quest

Mercy is meant for these. Each has a script on its quest alias that moves
the quest when the enemy dies. The power takes any of them only once
hostile and down.

| Where | Enemy |
| --- | --- |
| Skyrim | Kematu (`MS08`, one of two outcomes); the camp boss in the Companions' `CR09`; Boethiah's champion (`DA02`) |
| Dragonborn | the Ebony Warrior |
| Hendraheim | Eydvina, the warrior |
| Saints & Seducers | the two bandits carrying notes; the arcane blacksmith |
| Netch Leather | the riekling chief and the four hunting rieklings |
| Spell Knight Armor | the three Forsworn |
| Bow of Shadows | the assassin |
| Orcish Scaled Armor | the Thalmor spy |

**Probable gap: the white stag in Ill Met by Moonlight (`DA05`).** It is
Protected, its death brings the next step, and it is not aggressive. If it
never turns hostile, no ally can finish it and Mercy refuses it.

Protected with no death script found, so not known whether they must die:
the necromancer in the bone wolf Creation, Bjormund in the Dragonplate
Creation, and the other six camp bandits in Saints & Seducers.

## C. Quests that ask whether the player was the killer

| Quest | Effect if someone else makes the kill |
| --- | --- |
| Rejoining the College, rogue wizard (`MGRRogue`) | The target's death script sets stage 20 only for the player's kill. **Possible dead end**: the quest's own stage scripts were not found, so another route is not ruled out |
| Lost Legacy (Dragonborn, `DLC2SV01`), Vahlok and two minibosses | The scene that translates each word wall starts only for the player's kill. Vahlok's death still sets stage 50. **Possible dead end** for the minibosses |
| The Staff of Magnus, Estormo (`MG07`) | Stage 70 is set only for the player's kill. The objective to return to the College already shows before it, so it probably does not block |

Mercer Frey has a script of this kind among the game's files, but it is
not attached to him. He is not a case.

The maintainer reports (2026-12-28) completing the **whole Thieves Guild
questline** as a pacifist in vanilla play, without this mod. That agrees
with the finding on Mercer. How Mercer died in that run is not recorded.

## D. Killing is the point

Recorded so nobody mistakes them for bugs: the Dark Brotherhood line (the
bride's statue and Astrid's end both name the player as killer) and
Boethiah's sacrifice (the friend on the pillar, and the conduit).
**Correction (2026-12-29):** the Dark Brotherhood does not have to break a run.
The maintainer has finished it without a credited kill or crime by turning on
Astrid when she kidnaps the player. Clavicus
Vile's quest offers sparing Barbas. Weapons that kill in the player's name
when the player uses them: Mehrunes' Razor and the Wabbajack.

## Handling the campaign endings

Options, for kind A:

1. **Get there first, with a kill that names nobody.** While the oath
   holds, the mod finishes the enemy just before the game's script does.
   If it works, no counter rises, so the present rules stand unchanged.
2. **Take the count back afterwards**, as Mercy does. This needs a new
   exception: the rule allows taking back only what the mod's *own* script
   kill added, and these kills are the game's.
3. **Accept the kill** and let the oath forgive it. The record is no
   longer clean.

**Recommendation: 1.** How it would look:

- **Miraak:** once his death scene is running, end the deferred kill and
  call `Kill()` with no killer, before the spell lands. The rest of the
  game's sequence does not check whether he is alive.
- **Harkon:** measure who is credited first. If it is the last to hit, an
  ally's last hit may be enough and nothing needs building. If not, do the
  same as for Miraak; his script already handles an early death and still
  finishes the quest.
- **Harkon's court:** the same call on those still alive, before stage 60.
- **Ildari:** hardest. The heart stone comes from the same script that
  makes the kill, so finishing her first may lose the stone.

What it costs:

- It is special handling for named fights. The maintainer has ruled out
  setting other quests' stages and keeping a table for every quest
  (P11). This sets no stage, but it does read which fight is running.
- The timing is untested, and so is whether an unnamed kill goes
  uncredited in these scenes. A plain `Kill()` did not kill Alduin.
- The expansions need not become required files: a vanilla script can look
  a record up by file name.

### Limits on any such handling

Agreed by the maintainer on 2026-12-29, for whatever is built under Q1.
They approve no implementation.

- It acts only while the oath holds. Without the oath, the game runs
  exactly as it does unmodded.
- It acts only on the named actors, and only inside the specific vanilla
  death sequence, once that sequence is confirmed to be running.
- It sets no quest stage.
- It never kills anyone who would have survived. Harkon's court is the
  case to watch: the game clears them on the Dawnguard side only.
- **If the scene or the timing is uncertain, it does nothing.** The game's
  own kill then happens, and the oath judges it as usual.
- Clean counters are not enough to call it working. The whole ending must
  play too: a death that comes early may upset Miraak's death scene or the
  clearing of the court even though no script checks for it.

## For the crime oath: crimes a quest forces

A note for later. The oath to commit no crime is an idea in
[PLAN.md](PLAN.md); it is not agreed or built.

The maintainer reports (2026-12-28) that in vanilla play the Thieves Guild
questline can be finished with almost no crime. The one exception is an
**unavoidable trespass at the wizards' tower**. They expect it to need
special handling, as Protected enemies did, and perhaps a few other quests
too.

What the game's files say, taking this to be Calcelmo's quarters in
Markarth during Hard Answers (`TG06`). Not tested in the game:

- The area is three cells, `MarkarthWizardsQuarters01` to `03`. All are
  private and owned by the court wizard's faction.
- The first, the museum, is made public if the player gets permission
  (stage 1 of `dunMarkarthWizardsQuarters`).
- No stage of that quest makes the other two public. When Hard Answers
  sets the area up, its script has the comment "Clear ownership to
  prevent trespass warnings", but the only line under it that touches a
  cell is switched off.

Possible handling: while the crime oath holds and the quest needs the
player there, make those cells public with `SetPublic(True)`, the call the
game itself uses for the museum, and undo it afterwards. Unknown: whether
that stops the trespass from being counted, and what it does to the
guards. The alternative is for the oath to forgive that one trespass.

**Settled 2026-12-29:** none of that is needed. The crime oath takes every
trespass off the record ([OATHS.md](OATHS.md)). The maintainer adds that passing
through the wall with a bucket counts one trespass instead of two.

A later search of the scripts for bounties and jail (2026-12-29), read from
files except the mine, which was played:

| Where | What it does |
| --- | --- |
| Cidhna Mine (`MS02`), after The Forsworn Conspiracy | Guards add a 1,000 bounty and jail the player. The game clears the bounty at the end |
| Commander Maro's ambush (`DB09`) | 1,500 bounty. Avoided by turning on Astrid |
| The Heart of Dibella (`T01`) | A bounty, it seems only if caught |
| A dead-body random event (`WIDeadBody01`) | 100 bounty, or jail. What starts it is not known |
| Someone objecting to a dropped item | 10 bounty, depending on the answer |

The crime oath covers all of these with one rule and names none of them.

## Decisions

- [x] **Q1, decided 2026-12-29: (a), Miraak, Harkon and his court, as the
  only special cases.** The maintainer's reason: these stories are forced on
  the player, and otherwise an oath holder cannot clear them from the quest
  log. See the two goals in [PLAN.md](PLAN.md). The original entry follows.
- **Q1 as first written. Special handling for the campaign endings?** (a) Yes, for
  Miraak, Harkon and his court only; (b) also Ildari and the puzzle
  boss; (c) no named fights. Recommendation: (a), because both finales
  stop a clean record and the others are optional quests. A yes allows
  experiments within "Limits on any such handling"; the implementation is
  approved separately, with their results in hand. Blocks: any work on
  kind A.
- [ ] **Q2. The white stag.** Should Mercy also accept a Protected animal
  a quest needs dead, though it is not hostile? Recommendation: test the
  quest first. Blocks: nothing yet.

## Tests to run first

Not started. Each on a save that can be thrown away.

1. **Harkon:** an ally makes the last hit; compare the six counters before
   and after. Then the player makes it.
2. **Harkon's court:** start the fight with some of them alive and see
   which counters rise. Vampires raise two each (People and Undead,
   measured 2026-12-28).
3. **Miraak:** confirm which counters rise when the player never hits him.
4. **The white stag:** does it ever turn hostile, and can an ally finish
   it?

Then, for each finale the mod handles:

5. **The whole ending plays:** dialogue, rewards, objectives and the way
   out, compared with an unmodded run.
6. **The six counters** are the same before and after.
7. **Without the oath,** the same fight runs as it does unmodded.
8. **Nobody else is affected:** other actors in the fight live or die as
   they do unmodded.

## What this audit can miss

- Conditions kept in dialogue, scenes or the game's event system rather
  than in scripts.
- A script that stores the killer and checks it later.
- Quests with no ally available, where the player is simply the only one
  there to fight. This is probably the most common obstacle in play, and
  files cannot show it.
- Enemies protected on their own record rather than by a quest were
  counted by the earlier survey but not read one by one here.
- Creations not installed on this PC, and later game updates.

The scan scripts and raw output are on the maintainer's PC in
`Skyrim Pacifist Mod\QuestAudit`. They are not in the repository.

## Speech checks

For the Oath to Bend No Will, 2026-12-31. Dialogue and scripts of Skyrim and its
three DLCs, **read, not played**. 230 lines can raise Persuasions, Bribes or
Intimidations. Creation Club content was not read.

**No main or faction questline was found to need one.** That covers the main quest,
the College, the Thieves Guild, Olaf's verse (`MS05`), Dawnguard on both sides, and
Dragonborn.

### Quests that reach the player unasked

This is the case that matters: rule 12 in [OATHS.md](OATHS.md).

| Quest | How it arrives | Way through without a speech success |
| --- | --- | --- |
| Cicero, "Talk to the strange jester" then "Delayed Burial" (`DB01MiscObjective`, `DB01Misc`) | Overheard once at Whiterun's stables | **Offer Cicero help, then turn on Astrid.** The first entry completes and the second fails. Every other end found is a persuasion |
| Eltrys's note, The Forsworn Conspiracy (`MS01`), then Cidhna Mine (`MS02`) | He walks up after the attack in Markarth's market | Find the evidence yourself. Margret's room and the way to Thonar are behind locked doors. In the mine, a shiv gets past Borkul |
| Kidnapped spouse (Hearthfire) | A bandit walks up | Pay the ransom; it is not a bribe |
| Calcelmo's letter (`WIAddItem07`) | Courier | Accept his price |
| Museum in Dawnstar (`DA07intro`) | Courier or talk in town | Visiting clears it |

**The game's own fault, not the mod's:** if the player only has "Talk to the strange
jester" when Astrid dies or they join her, Cicero is removed and no script clears the
entry. Talk to him before dealing with Astrid. If he was never heard of, the
stables can no longer add the entry.

Not known: whether taking Weylin's note and Thonar's journal counts as stealing. It
matters only with the crime oath. See S6 in OATHS.md.

### Quests with no other way found

None of these reaches the journal unasked: each needs a line the player picks. Two
of them have someone who **speaks first**, so where the choice lies is set out below
the list.

- The House of Horrors (`DA10`) and The Taste of Death (`DA11Intro`, `DA11`).
- Erik in Rorikstead; Sanuarach Mine, unless the mercenaries are fought; Captain Aldis,
  unless outranked in the Legion.
- Riften: Lynly for Sibbi, Haelga's Marks of Dibella, Wujeeta's supplier (part of
  becoming Thane).
- Bralsa Drel in Raven Rock; Nikulas in Skaal Village.

**The House of Horrors.** Tyranus, the Vigilant in Markarth, walks up to the player
outside the abandoned house. His greeting adds nothing to the journal. Only the
answer "Do you need any help?" does (`DA10` stage 10). "No, I haven't.", "I'm not
sure.", "Sorry. I don't know anything." and "Why are you asking?" do not. The separate
entry "Speak to the witchhunter about the abandoned house" (`DA10MiscObjective`)
comes only from asking an innkeeper in Markarth for rumours, and his greeting
completes it.

**The Taste of Death.** Eola speaks first inside the Hall of the Dead. The hall is
locked, and Verulus gives its key only after a persuasion or bribe, so under the oath
only a player who opens the lock meets her. Then the answers matter: "Where is this
place?" and even "I want no part of this." start the quest (`DA11` stage 10).
"Your tricks won't help you, monster!" does not; she attacks instead. The quest
fails if she dies. "Speak to Verulus about the Hall of the Dead" (`DA11Intro`) comes
only from asking an innkeeper for rumours. Without a speech success, the way found
to clear it is to open the hall's lock and meet Eola: once `DA11` starts, Verulus can
be told the hall is safe. `DA11` itself then needs him persuaded or bribed, or fails.

### Lines that count without a label

- "Falk asked me to check it out." (`DA15`): a persuasion.
- "Are you going to tell me, or am I going to have to beat it out of you?" and "I can
  break some of your bones..." (`MQ202`): intimidations.
- "Money's not going to do you much good after I've killed you." (Hearthfire
  bandit): an intimidation.
- Asking a friend for a distraction at the Thalmor Embassy, and a few lines on the
  vampires' side of `DLC1VQ03`.
