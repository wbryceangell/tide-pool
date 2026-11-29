# Tide Pool

A small Godot 4 game built entirely by Claude agents from task cards, as a working demo of an agent pipeline: a design document goes in, and a playable, tested Windows build comes out, with no manual editing in between.

The game is in [`design/gdd.md`](design/gdd.md): feed three species trapped in a rock pool until the tide comes back.

## Deliverables

**Pipeline Repository Link:** this repository.

**Pipeline Run Video Link:** _added after the recorded run_

### Integration breakdown

**Target game engine:** Godot 4.7 (GL Compatibility renderer), exported to Windows.

**Automated flow:** Agents write Godot's own file formats (`.gd` scripts, `.tscn` scenes, `.tres` data resources) straight into the project folder, which is the Godot project root (`res://`). Nothing is converted, copied, or reformatted by hand on the way in. Three things make that output run in the scene as it lands:

1. **Contracts fix the seams in advance.** Before any maker runs, the orchestrator commits [`game/contracts/`](game/contracts/): the `Events` autoload whose signals carry everything between folders, the data shapes (`CreatureData`, `PoolRules`), and the paths where each folder's scenes live (`Scenes`). Each maker builds against those, so the content agent's `.tres` files, the creatures agent's scene, and the UI agent's HUD all plug into the pool scene without anyone wiring them by hand.
2. **The game reads data, never hard-coded numbers.** The pool scene loads every species file in `game/data/creatures/` when a run starts. A new or retuned `.tres` from the content agent changes the game with no code change.
3. **Godot's own command line is the gate.** Every card and every merge runs [`tools/check.sh`](tools/check.sh): a headless import (catches broken scenes and scripts), the GUT test suite, a 240-frame headless run of the real main scene, and a guard that the agent wrote only its own folders. The final merge also exports the Windows build, launches the exported `.exe`, and takes a screenshot of the running pool. `main` moves only when every step passes.

## How the pipeline runs

```
design/gdd.md ──► game/contracts/ ──► agents/cards/TP-*.md ──► workflow batch ──► main
 (human +         (orchestrator)      (orchestrator)            │
  orchestrator)                                                 ├─ Makers 1, in parallel, each in its own git worktree:
                                                                │    TP-01 content (haiku)   → game/data/*.tres
                                                                │    TP-02 creatures (sonnet) → game/creatures/
                                                                │    TP-03 UI (sonnet)        → game/ui/
                                                                ├─ Merge 1: integrator (opus) merges, checks twice, fast-forwards main
                                                                ├─ Makers 2: TP-04 pool (sonnet) → game/pool/, the main scene
                                                                └─ Merge 2: checks twice, Windows export, launch, screenshot
```

| Role | Who | Writes |
|---|---|---|
| Orchestrator | Claude (Opus), in a session with the human | `design/`, `game/contracts/`, `agents/cards/`, the workflow |
| Makers | Claude agents of type `maker` ([`.claude/agents/maker.md`](.claude/agents/maker.md)) | Only their card's folder |
| Integrator | Claude agent (Opus) | Merges, deletes merged cards |
| Human | The designer | Approves the GDD; plays the build |

The rules every maker follows are in [`agents/conventions.md`](agents/conventions.md); the card format, models, and batch steps in [`agents/cards/README.md`](agents/cards/README.md). Every agent returns a structured result ([`.claude/workflows/batch-schemas.js`](.claude/workflows/batch-schemas.js)), and the orchestrator reads only those.

### Running it yourself

You need Claude Code, Git Bash, Node, and Godot 4.7.2 with its export templates (the check expects `/c/Godot/Godot_v4.7.2-stable_win64_console.exe`, or set `GODOT`).

1. Open a Claude Code session in this folder.
2. Ask it to run the workflow at `.claude/workflows/batch-1.js`.
3. When it finishes, `node tools/process/cost_tally.js --append` writes each agent's tokens, cost, and time to `agents/logs/budget-log.csv`.
4. Play `build/windows/TidePool.exe`, or open the project in Godot and press F5.

`tools/check.sh` runs every check by hand; its header lists the options.

## Pipeline audit and cost analysis

See [`docs/audit.md`](docs/audit.md).

## Assets and licence

There are no image or sound files: everything on screen is drawn in code. GUT (`addons/gut/`) is MIT-licensed; its licence is in that folder.
