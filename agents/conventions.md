# Conventions

Read this with your task card. The card says what to build, and this file says how.

## Starting your card

1. **Read only what you need:** your card, this file, `game/contracts/` (every file is short), the GDD sections your card's `reads:` line names in `design/gdd.md`, and the README of each folder you write.
2. **Branch first:** `git switch -c card/<your card id> main` in your worktree.
3. **Check with `tools/check.sh`** ("Checking your work"). Run it once right after branching, so you know main passes.

## Your folders

| Maker | Writes |
|---|---|
| Content | `game/data/` |
| Creatures | `game/creatures/` |
| Pool | `game/pool/` |
| UI | `game/ui/` |

You can read any file. Write only your card's `folders:` line; `tools/checks/guard.js` fails a branch that writes anywhere else. If you need a change outside your folders, including a contract change, stop and say so in your result (`needs_outside`).

## Talking across folders

- Cross-folder events go through the `Events` autoload (`game/contracts/events.gd`). Emit and connect to its signals; never reach into another folder's nodes.
- Cross-folder data uses the Resource shapes in `game/contracts/` (`CreatureData`, `PoolRules`). Content writes `.tres` files of those shapes; code reads them and never hard-codes their numbers.
- One folder finds another's scene or data only at the paths in `Scenes`. Pellets follow `Food`. Physics layers come from `Layers`, never raw numbers.

## Build for many

- Never name a species in code: no `&"goby"` in an `if` or `match`. Pick behaviour from a field of its `CreatureData`. A fourth species must need only a new `.tres` file.
- Find species by folder: load every `.tres` in `Scenes.CREATURE_DIR`.
- Every tuning number lives in a data shape. If your card needs a number that isn't in one, use a named `const` and list it in your result's `tunables_needed`.

## GDScript

- Godot 4.7, GL Compatibility. Static types everywhere: `var hunger: float = 1.0`, `func eat() -> void:`.
- `snake_case` files, functions and variables; `PascalCase` for `class_name` and nodes. One script per scene root.
- All art is drawn in code with `_draw()` in the GDD's palette. The repo holds no image files.
- A scene or resource you write by hand uses Godot's text format (`[gd_scene format=3]`, `[gd_resource type="Resource" script_class="CreatureData" format=3]`) with no `uid=` attributes.

## Tests

- GUT tests live next to the code: `game/<folder>/tests/test_<thing>.gd`. Every card adds tests for its "done when".
- Test behaviour, not construction: a signal emitted, a state reached, a number read from data. Never pin node names or call order.
- Read data, don't pin it: take species from the data folder by field (the one with `feeds == WATER`), never by id. A test that needs data before Content's files exist builds a `CreatureData.new()` itself.
- No wall-clock waits. Drive time by calling `_process(delta)` or `_physics_process(delta)` yourself, or wait on physics frames or a signal.
- Never write to a loaded data resource in a test; `duplicate()` it first.

## Checking your work

You can't see or play the game, so you check only through Godot's command line. `tools/check.sh` imports twice, runs the GUT suite, runs the main scene for 240 frames headless, and on a `card/*` branch runs the folder guard. Its last line is the verdict.

- `tools/check.sh -t test_thing.gd` runs one test script while you work (verdict `check: PASS, partial`, which doesn't count).
- `tools/check.sh --shot res://game/pool/pool.tscn build/<card id>.png` adds a windowed screenshot. Read the PNG and fix what's plainly wrong before you report.
- `$GODOT` defaults to `/c/Godot/Godot_v4.7.2-stable_win64_console.exe`.
- Godot can end any run with `ObjectDB instances were leaked` or `resources still in use at exit`; ignore those. Any other `ERROR` or `SCRIPT ERROR` is real.

## Finishing a card

1. A full `tools/check.sh` (no `-t`) ends `check: PASS` on the commit you report. Visual cards also took and looked at their screenshot.
2. Update the **Reference** section of each folder README you wrote: public functions, signals used, node paths, as the folder is now.
3. Commit on `card/<card id>` with the card id first: `TP-02: Creatures seek, eat and starve`. Don't push or merge, and leave your card file in place.
4. Return the `MAKER` result (`.claude/workflows/batch-schemas.js`): each "done when" condition with its evidence, and anything the orchestrator must know.

**Two fixes per failure.** If a check still fails the same way after two fixes, stop and report it with your best root cause. Never edit another folder's tests to get green.
