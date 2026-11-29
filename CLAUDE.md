# Tide Pool

A small Godot 4 game built by Claude agents from task cards in workflow batches. The design is `design/gdd.md`. `README.md` explains the pipeline.

**Maker sessions:** your task card in `agents/cards/` and `agents/conventions.md` are all you need.

**Orchestrator sessions:** you own `design/`, `game/contracts/`, `agents/`, and `.claude/`, and ship no other game code. Launch a batch with the Workflow tool on `.claude/workflows/batch-<n>.js`, read only its structured result, then run `node tools/process/cost_tally.js --append` and update `docs/audit.md`.

- Write only your own folders. Folders meet only through `game/contracts/`.
- Check work only through `tools/check.sh` (Godot's command line).
- Makers commit on `card/<id>` in their own worktree, card id first in the message; the integrator merges into `main`.
