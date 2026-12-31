# Handoff: where the work stands

Read this first, then the documents it links. It records what is not
written anywhere else. Updated 2026-12-31.

## State

- **Both oaths are merged:** the life oath with Oathkeeper's Mercy (pull requests
  #5 and #11), and the crime oath with the shared base (#13). The quest audit is
  merged too (#12).
- **Tested build: `eea19e8`**, 2026-12-30. The scripts and plugin on `main` are the
  same. Checks still open: C7, C10 and B6. How it works, every decision,
  installation and the checklist: [OATHS.md](OATHS.md).
- **In review, on the branch `feature/victory-oath`:** the Oath to Relish No Victory
  with Oathkeeper's Peace, and Bunnies Slaughtered in the life oath. Tested on
  `59f704c`, and after the first review on `d885328`, 2026-12-31. Open: a real
  backstab and a real disarming (V6), and mercy on the changed script (V14).
- `Data/PacifistMode.esp` was extended by a script, not in the
  Creation Kit.
- The compiled `.pex` files are deliberately not in the repository.

## Next step

Get the pull request for the new oath reviewed. The PC has its plugin
from `aeadb15` and compiled scripts that match `d885328`.

After that, none started:

- Oath to Bend No Will, then Oath to Invite No Curse: see "Later oaths" in
  OATHS.md. The second needs two tests in the game first.
- Miraak, then Harkon and his court: the only agreed special cases. See
  [QUEST-AUDIT.md](QUEST-AUDIT.md).
- Mercy on an ordinary living person, Hendraheim's warrior being the case the
  maintainer cares about. C9 passed on a vampire, which counts as a person.
- Xbox build and packaging. It must decide whether to blank the Windows user and
  computer names that the compiler writes into each `.pex`.

The branch `experiment/bleedout-finish` holds test builds and is not to be
merged.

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
