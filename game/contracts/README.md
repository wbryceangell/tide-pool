# game/contracts/

Owned by the orchestrator. The only place folders meet. Changes only between cards, never while a maker runs, and lands only when `tools/check.sh` passes.

| File | What it fixes |
|---|---|
| `events.gd` | The `Events` autoload: every signal that crosses a folder |
| `creature_data.gd` | `CreatureData`: one species, written by Content in `game/data/creatures/` |
| `pool_rules.gd` | `PoolRules`: one run's rules and palette, at `Scenes.RULES` |
| `scenes.gd` | `Scenes`: where each folder's scenes and data live, and the creature scene's `setup` |
| `food.gd` | `Food`: how creatures find and eat the pool's pellets |
| `layers.gd` | `Layers`: physics layer bits |
| `body_art.gd` | `BodyArt`: draws a body (fish, crab, star) the same way in the pool and the HUD |

`tests/test_contracts.gd` keeps every int and float field range-hinted, so it can be tuned in the inspector, and checks `Events` has every signal.
