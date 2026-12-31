# skyrim-pacifist

A vanilla Papyrus mod for Skyrim Special
Edition. Start with
[docs/HANDOFF.md](docs/HANDOFF.md), then
[docs/PLAN.md](docs/PLAN.md).

- Follow [REVIEWING.md](REVIEWING.md) for
  all pull request work:
  @REVIEWING.md
- Follow [WORKFLOW.md](WORKFLOW.md) when
  authoring pull requests:
  @WORKFLOW.md
- Follow [PREFERENCES.md](PREFERENCES.md)
  for local time and notifications:
  @PREFERENCES.md
- Follow [CONTINUITY.md](CONTINUITY.md)
  for decisions and session handoffs:
  @CONTINUITY.md
- Those four files are unchanged copies
  of the masters in `Gastly92/agent-city`.
  Change them there first, never here.

## This repository

- There is no CI. Say so in readiness
  comments; do not report checks as
  passed.
- Nothing can be compiled or run outside
  the maintainer's Windows PC. Papyrus
  sources compile only in the Creation
  Kit, and behavior is checked only in
  the game. Do not claim a compile or a
  runtime result until the maintainer
  reports it, and record which commit
  the report belongs to.
- The maintainer mostly works from a
  phone. Make every change that does not
  need Windows, and say plainly what
  does.
- Never reset stats or alter or delete
  saves, in code or in test steps. Three
  exceptions, and nothing more:
  - Decided 2026-12-28 (P13 in
    docs/PROTECTED.md): the mod may take
    back a kill count that its own
    script kill just added.
  - Decided 2026-12-29 (docs/OATHS.md):
    while the crime oath holds, the mod
    may take these back to 0:
    Trespasses, Total Lifetime Bounty,
    Largest Bounty, Times Jailed, Days
    Jailed, Fines Paid and Jail Escapes.
    Never a counter of a real crime.
  - Decided 2026-12-30 (docs/OATHS.md):
    the mod may take back the one Brawls
    Won mark that its own Oathkeeper's
    Peace power causes. Never a brawl won
    any other way.
- Vanilla Papyrus only: no SKSE and no
  native plugins, so the same scripts
  can work on PC and Xbox.
- Compiled `.pex` files carry the
  builder's Windows user and computer
  name. Do not commit them without the
  maintainer's decision.
