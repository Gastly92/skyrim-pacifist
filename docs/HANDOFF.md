# Handoff: where the work stands

Read this first, then the documents it links. It records what is not
written anywhere else. Updated 2026-12-29.

## State

- **Milestone 2, the oath controller, is merged** (pull request #5). In
  the game it is the *Oath to Take No Life*. Behaviour, limits and
  decisions: [CONTROLLER.md](CONTROLLER.md). What was tested, on which
  commit, and what was not: [CONTROLLER-TEST.md](CONTROLLER-TEST.md).
- The last compiled controller **on main** is commit `ffc807c`; nothing
  later on main changed a script. That is not what is installed on the
  PC: see "State left by the experiment sessions" below.
- `Data/PacifistMode.esp` in the repository is the plugin from the
  maintainer's PC. The compiled `.pex` files are deliberately not in the
  repository; the maintainer keeps them on the PC.
- The older v1 rules in [PLAN.md](PLAN.md) are partly superseded; the note
  at the top of that section says how.

## Next step

**Milestone 3: Oathkeeper's Mercy.** While the oath holds, the player has
a power that finishes a hostile enemy who is down and protected; the mod
takes back what that one kill adds to the counters. Decisions P13 to P15 in
[PROTECTED.md](PROTECTED.md) set this direction. P7 (accept
alias-protected enemies as a limit) was rejected, its experiment was run
as P10, and P1 to P6 are superseded. The feature is built and works on a
quest-protected wolf and on Alduin; behaviour, Creation Kit steps,
checklist and results are in [MERCY.md](MERCY.md). Next actions: the
open review findings are answered (P17 is decided: accepted), then the pull
request is reviewed and merged. After that, a first use on a person,
Hendraheim's warrior being the case the maintainer cares about, watching
Murders and bounty. Also open: P16, the order of the translation work.

The experiment's script is on the branch `experiment/bleedout-finish`
(`3bb0068`, `b38badc`, `19baa9b`), with the later alias-protection test
script beside it. These are test builds and are not to be merged.

This replaces the Alduin-only patch that earlier documents name as the
next milestone. Alduin is now the first test case of the general rule, not
a patch of his own. The edited `MQ305` fragment from the experiment is not
to be shipped.

Other work, none started and none agreed in detail:

- Remaining controller tests: the "Unverified" list in the checklist.
  Scripted-scene items J1 and J2 are wanted before any public release.
- The blessing for oath holders: an idea only, recorded in the plan. Do
  not build it without a design from the maintainer.
- Optional crime and weapon rules. The maintainer has since raised the
  idea of making these separate oaths, each with its own blessing: see
  "Undecided: more oaths" in the [plan](PLAN.md). An idea only.
- Xbox build and packaging. It must decide whether to blank the Windows
  user and computer names that the compiler writes into each `.pex`.

## Open questions for the maintainer

- [ ] **H1. Full load order.** Which Creations are installed on the test
  PC, and is Survival Mode switched on for the test character? Only
  "Survival Mode is present" is recorded. Blocks: an exact test record.
- [ ] **H2. Two wordings never written down.** What the game showed for
  two quick kills ("an animal" or "2 animals"), and the Bunnies
  Slaughtered value after a rabbit kill. Blocks: checklist F1 and F2.

## The maintainer's PC

Facts from the test sessions that a new session cannot see:

- Steam, Skyrim Special Edition 1.7.104.0.8, with the Creation Kit.
- Script sources go in `Data\Source\Scripts`; compiled scripts appear in
  `Data\Scripts`.
- The Alduin experiment's files (`QF_MQ305_00046EF2.pex`,
  `QF_PacifistStatProbe_01000D62.pex`, `PacifistAlduinTest.esp`,
  `PacifistStatProbe.esp`) were moved out of `Data` into a folder named
  `Skyrim Pacifist Mod\AlduinExperiment`. The edited
  `QF_MQ305_00046EF2.psc` is probably still in the source folder.
  Milestone 3 will want these.
- Test saves on a disposable level 1 character near Riverwood: **Save 0**
  (no oath, zero kills, made before the plugin) and **Save A** (oath
  sworn, zero kills). Save A was made with an earlier build; saves made
  before commit `ffc807c` carry two variables the script no longer has,
  which the game drops on load.

State left by the experiment sessions of 2026-12-27 and 2026-12-28:

- **The controller installed in `Data` is `be5bb1c`** from
  `feature/oathkeepers-mercy`, source and compiled script, not main's
  `ffc807c`. It replaced the experiment build `19baa9b`. The installed
  `PacifistMode.esp` also has that branch's new records. The `ffc807c`
  source and compiled script are backed up in
  `Skyrim Pacifist Mod\BleedoutExperiment\backup-ffc807c`.
- The throwaway plugin `PacifistAliasTest.esp` and its script (`f00a36d`)
  are in `Data`, switched off in the load order.
- Test saves: Save16 (Riverwood, no oath, zero kills), Save18 (the same,
  oath sworn, wolves at the village), Save19 (made in the middle of a
  mercy), Save14 and Save20 (Sovngarde, oath sworn, before Alduin). Copies
  of 14, 16, 17 and 18 are in `Skyrim Pacifist Mod\SavesBackup`.
- Papyrus logging is switched on in `Skyrim.ini` (`bEnableLogging`,
  `bEnableTrace`, `bLoadDebugInformation`); the original file is beside
  it as `Skyrim.ini.before-papyrus-logging.bak`. Logs are written to
  `Documents\My Games\Skyrim Special Edition\Logs\Script`.
- New manual saves in Sovngarde from that session: one before Tsun, one
  outside the Hall of Valor before clearing the mist (made 1:44 PM
  Pacific, the start point of the passing run). The Skuldafn saves of
  2026-12-17 are still present.
- The in-game Print Screen key writes `ScreenShotN.png` into the game
  folder; that is how the maintainer captured the test boxes.
- An agent session running on the PC itself can read those screenshots
  and the installed files, and place a `.psc` in the source folder. The
  maintainer still compiles and plays.

## Working with the maintainer

- They mostly work from a phone and go to the PC for Creation Kit and
  game steps. Do everything that needs no Windows first.
- At the PC they want slow, numbered, one-step-at-a-time instructions, and
  they report back with photos or short answers. A short answer such as
  "it worked" does not say which checks were run: ask, or record it as
  unitemised.
- To get a new script onto the PC they download the branch as a zip, copy
  the `.psc` into the source folder and compile. They do not use git on
  the PC.

## Creation Kit behaviour seen on that PC

- Opening an existing plugin to edit it: in **File → Data**, tick the
  masters, select the plugin and click **Set as Active File**.
- Load warnings at start-up were answered with **Yes to All**.
- The compile window closes by itself when a compile succeeds. Check the
  date and time of the `.pex` in `Data\Scripts` to confirm.
- A new quest must be created with **OK** and then opened again before
  its other tabs work. The same holds for a new magic effect before its
  script list works: it first shows a placeholder.
- In a Message record, select the button row, then type the text in the
  **Item Text** field. Typing with only the row selected does nothing.
- **File → Save** asks for a file name only the first time.
